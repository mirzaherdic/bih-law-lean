# MH-221: Kanton Sarajevo, Zakon o visokom obrazovanju: what was compared, proposed, dropped and left

## 1. Read in full

- `corpus/canton-sarajevo/zakon-o-visokom-obrazovanju/` (KS): Zakon o visokom obrazovanju, Službene novine Kantona
  Sarajevo 36/22, 28/25 (meta.json; no consolidated text: the base is the 36/22 gazette text, the amending law 28/25
  applied by `scripts/corpus/amend.py` from `scripts/corpus/amendments/canton-sarajevo-zakon-o-visokom-obrazovanju.json`).
  28/25 replaces čl. 31 (tuition), inserts čl. 172a (Normativi i standardi) and replaces čl. 175 st. 5 and 11 (30.09.2025
  becomes 30.09.2028); it enters into force on the eighth day after publication on 17. 7. 2025 (its čl. 4, meta). The edit
  list's `expect` for čl. 31 shows the replaced st. 1 also began "(1) Na prijedlog senata, upravni odbor"; the rest of the
  2022 čl. 31 is not in corpus. All 181 entries read with `show.py articles` (čl. 1–180 and 172a): definitions and scope
  (čl. 1–4) first, then the supervision, penal, special (Univerzitet u Sarajevu), transitional and final articles (čl.
  155–180), then the rest in order. Printing notes in meta read (kept slips such as 'traje traje' čl. 89 st. 3, 'listi
  listi' čl. 127 st. 2, čl. 170 'Teološki fakulteti … zadržava'). The act never names the framework law; it has no clause
  applying it subsidiarily or deferring to it.
- `corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` (FW): Službeni glasnik BiH 59/07, 59/09, all
  66 articles.
- `corpus/state/odluka-o-kriterijima-za-akreditaciju-visokoskolskih-ustanova-u-bosni-i-hercegovini/` (Odluka 96/16):
  preamble, čl. 1–3 and the ten criteria; qualitative only, nothing in KS collides with them.
- `corpus/state/pravilnik-o-vodjenju-drzavnog-registra-akreditiranih-visokoskolskih-ustanova-u-bosni-i-hercegovini/`
  (state Pravilnik, 2024): preamble and čl. 1–15 (the Agency keeps the register, čl. 2; the education authorities send
  changes and closing decisions, čl. 8; changes are entered by the Agency, čl. 11). Read for KS čl. 157 st. 3–4 (section 3).
- `corpus/fbih/zakon-o-radu/` (ZOR), cited by KS čl. 139 st. 1 (26/16, 89/18) and by name in čl. 142 st. 1, 144 st. 1: čl.
  1, 56, 73, 74, 94 (searches for 'zdravstven… sposobnost' and '65 godina').
- `corpus/canton-sarajevo/zakon-o-odgoju-i-obrazovanju-u-osnovnoj-i-srednjoj-skoli-u-kantonu-sarajevo/` only where it meets
  higher education (search 'visok|fakultet|univerzitet'): čl. 42 st. 2 (agreement Ministry–universities on teaching
  practice), čl. 61 st. 3 (external matura to be valorised towards higher education institutions); no collision.
- Cited by KS but not in corpus, so not used: the state Zakon o zaštiti ličnih podataka (čl. 83 st. 5), the KS Zakon o
  naučnoistraživačkoj djelatnosti 26/16 (čl. 28 st. 1, 68 st. 6, 73, 129, 131, 175 st. 10), the KS Zakon o studentskom
  organizovanju 11/10 (čl. 29 st. 1), the RBiH Zakon o ustanovama (čl. 178 st. 4), the FBiH Zakon o budžetima and Zakon o
  trezoru (čl. 26 st. 5, 166, 167), the Pravilnik o načinu uplate javnih prihoda (čl. 27 st. 2), the KS Pravilnik o
  korištenju akademskih titula 50/16 (čl. 175 st. 2), the replaced KS law 33/17 and its bylaws (čl. 179), the 2022 text of
  čl. 31 before 28/25.
- Binding force (as every earlier canton): FW čl. 63 st. 1 ('Zakoni Republike Srpske i kantonalni zakoni iz oblasti
  visokog obrazovanja uskladit će se s odredbama ovog zakona …'), st. 2 leaves to the cantons 'Sva pitanja … koja nisu
  regulirana ovim zakonom'. Every entity_vs_state candidate below carries the open question MH-149 recorded (whether the
  State could bind cantonal higher-education law; BiH Constitution čl. III), as BIH-0326, BIH-0330 and BIH-0701 do. KS,
  unlike ZDK (čl. 155) and USK (26/24 čl. 1 st. 2), does not refer to FW at all; the binding rests on FW čl. 63 alone.
- Existing findings read (`show.py findings --act …okvirni…`, 57; full text of BIH-0280, 0323, 0330, 0669, severities of
  the mirrored ones). Several KS pairs mirror certified findings of other legal orders; each candidate says which.

## 2. Proposed candidates (18)

Quotes verified with `python3 scripts/show.py article <dir> "<citation>"` (substring after whitespace normalisation,
" … " joining pieces in order); the check script and its output are in section 7. KS = Zakon o visokom obrazovanju,
Službene novine Kantona Sarajevo 36/22, 28/25. FW = Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini, Službeni
glasnik BiH 59/07, 59/09. C1–C14 are entity_vs_state (subject to the binding doubt), C15–C18 intra_act. C13, C14, C17 and
C18 depend on a doubtful reading and are the weakest.

### C1. Re-election of a rector or college director: four years 'i može biti ponovo izabran' (FW čl. 18 st. 5) vs four years 'sa mogućnošću još jednog izbora' and no third consecutive mandate (KS čl. 63 st. 5, čl. 175 st. 13–14)

- kind `permission_conflict`, scope `entity_vs_state`, severity low (as BIH-0326, BIH-0701, BIH-0790). Mirrors BIH-0326
  (certified, RS 'sa mogućnošću još jednog izbora', the same words).
- Norms:
  1. FW čl. 18 st. 5: "Rektor, odnosno direktor bira se na mandat od četiri godine i može biti ponovo izabran."
  2. KS čl. 63 st. 5: "Rektor univerziteta, odnosno direktor visoke škole ustanove se bira na mandatni period od četiri godine sa mogućnošću još jednog izbora."
  3. KS čl. 175 st. 14 (transitional, confirms the cap is on consecutive mandates): "Rektor/direktor visokoškolske ustanove, odnosno dekan/direktor članice zatečen na dužnosti u svom drugom uzastopnom mandatnom periodu danom stupanja na snagu ovoga zakona obavljat će svoju dužnost do isteka mandata na koji je izabran i ne može biti biran na istu funkciju rukovodioca u treći uzastopni mandatni period."
  4. KS čl. 175 st. 13: "i može biti biran na istu funkciju samo u drugi mandatni period."
  5. KS čl. 63 st. 1 (who elects): "Rektora univerziteta, odnosno direktora visoke škole bira i razrješava senat tajnim glasanjem natpolovične većine članova senata"
  6. FW čl. 63 st. 1: "Zakoni Republike Srpske i kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama ovog zakona u periodu od šest mjeseci nakon njegovog stupanja na snagu."
- Addressee: the senate electing the rector of a university or the director of a college (KS čl. 61 st. 1 tač. m, čl. 63
  st. 1; FW čl. 16 st. 2, čl. 18).
- Witness: the rector of the Univerzitet u Sarajevu elected for 2024–2028 and re-elected for 2028–2032 applies in 2032 for
  a third consecutive mandate and meets čl. 63 st. 2. KS allows 'još jednog izbora' only (and čl. 175 st. 14 shows the
  legislator reads it as barring a third consecutive mandate); FW makes him re-electable without a number. Control: the
  first re-election is allowed by both.
- Priority: different legal orders; no clause of either act defers to the other. Within KS, čl. 175 st. 13–14 agree with
  čl. 63 st. 5 (no intra-act pair).
- Doubts: (1) the reading of BIH-0326's other side (FW čl. 22 'izabrati svoja upravna i rukovodna tijela i odrediti im
  mandat'); (2) binding force. Not claimed: the dean (čl. 70 st. 3, one re-election): FW does not regulate deans.

### C2. Who may be elected rector: 'nastavnik u naučnonastavnom zvanju redovnog profesora' (FW čl. 18 st. 2) vs also a scientific adviser (naučni savjetnik) or an art-teaching full professor with a doctorate at a public university, and an associate professor or senior research fellow at a private one (KS čl. 63 st. 2–3)

- kind `permission_conflict`, scope `entity_vs_state`, severity low (one election in four years per university). New
  shape (no existing finding on rector eligibility).
- Norms:
  1. FW čl. 18 st. 2: "Za rektora može biti izabran nastavnik u naučnonastavnom zvanju redovnog profesora koji ispunjava uslove za to zvanje na univerzitetu na kojem se prijavljuje."
  2. FW čl. 18 st. 1 (context: public university): "Rektora javnog univerziteta bira senat na osnovu javnog konkursa."
  3. KS čl. 63 st. 2: "Za rektora javnog univerziteta može biti izabran član akademskog osoblja koji ima izbor u naučno-nastavno zvanje redovnog profesora, naučno zvanje naučnog savjetnika ili u umjetničko-nastavno zvanje redovnog profesora sa odbranjenim doktoratom umjetnosti, odnosno nauka, koji je u radnom odnosu sa punim radnim vremenom na tom univerzitetu."
  4. KS čl. 63 st. 3: "Za rektora privatnog univerziteta može biti izabran član akademskog osoblja koji ima izbor u naučno-nastavno zvanje vanrednog ili redovnog profesora, naučno zvanje naučnog savjetnika ili višeg naučnog saradnika te u umjetničko-nastavno zvanje vanrednog ili redovnog profesora"
  5. KS čl. 111 st. 3 (who is a teacher in KS): "Lica koja su izabrana u akademska zvanja iz stava (2) tač. a), b) i c) ovog člana su nastavnici"
  6. KS čl. 131 st. 1 (scientific titles come from another law): "U naučno i istraživačko zvanje može biti izabrano lice koje ispunjava uslove utvrđene Zakonom o naučnoistraživačkoj djelatnosti."
  7. FW čl. 63 st. 1 (as C1).
- Addressee: the senate (KS čl. 61 st. 1 tač. m, čl. 63 st. 1; FW čl. 16 st. 2, čl. 18 st. 1).
- Witness: a scientific adviser employed full time at the Institut za historiju, a member of the Univerzitet u Sarajevu
  (KS čl. 162 st. 1 tač. ff), who holds no teaching title, stands for rector; KS čl. 63 st. 2 lets the senate elect him; FW
  čl. 18 st. 2 admits only a teacher in the scientific-teaching title of full professor. Second witness: a full professor
  in an art-teaching title at the Akademija scenskih umjetnosti with a doctorate of arts: KS allows, FW names the
  'naučnonastavno' title only (FW čl. 27 st. 2 and čl. 29 keep the art titles apart). Control: a full professor in a
  scientific-teaching title is eligible under both.
- Reading: 'Za rektora može biti izabran X' read as an eligibility list (only X), as the KS act itself writes it for the
  dean (čl. 70 st. 4–5) and the director (čl. 63 st. 4). KS st. 2 widens X.
- Doubts: (1) whether FW čl. 18 st. 2 reaches private universities (st. 1 speaks of the public one; st. 2 is unqualified):
  the private-university limb (KS st. 3: associate professors, senior research fellows) rests on reading st. 2 as general;
  the public-university witnesses do not. (2) FW čl. 27 st. 2 groups 'naučnonastavna i umjetnička zvanja'; a certify
  session may hold that an art-teaching full professor counts (then only the scientific-adviser witness remains). (3)
  Binding force.

### C3. Term of the student member of a public university's governing board: the senate appoints board members 'na mandat od četiri godine' (FW čl. 15 st. 2) vs the student representative the senate appoints serves one year (KS čl. 58 st. 2, 10)

- kind `duty_conflict`, scope `entity_vs_state`, severity low (as BIH-0322). Mirrors BIH-0322 (certified, RS one-year
  student member).
- Norms:
  1. FW čl. 15 st. 2: "Senat univerziteta imenuje i razrješava članove upravnog odbora na mandat od četiri godine, u javnoj i transparentnoj proceduri javnog konkursa."
  2. KS čl. 58 st. 10: "Članovi upravnog odbora imenuju se na period od četiri godine, sa mogućnošću još jednog izbora, osim predstavnika studenata čiji mandat traje godinu dana."
  3. KS čl. 58 st. 2 (the senate appoints the student member): "Upravni odbor javne visokoškolske ustanove kao univerziteta ima 11 članova – četiri imenuje osnivač, a ostale članove imenuje senat univerziteta od kojih je jedan predstavnik redovnih studenta."
  4. FW čl. 63 st. 1 (as C1).
- Addressee: the senate of a public university making one appointment, which fixes one term.
- Witness: the senate of the Univerzitet u Sarajevu appoints a regular student to the board in October 2026; KS čl. 58 st.
  10 fixes his mandate at one year, FW čl. 15 st. 2 requires the senate to appoint 'na mandat od četiri godine'. A term is
  one length; no appointment honours both.
- Doubts: as BIH-0322 (a student status that may end earlier; FW st. 2 read as fixing every senate appointment). For a
  public college (KS st. 3) FW st. 2 ('Senat univerziteta') does not apply, and KS st. 3 has no student seat. Not claimed:
  'sa mogućnošću još jednog izbora' (FW silent on renewal); KS st. 5 leaves the senate's selection procedure to the
  statute (FW's 'javnog konkursa' not contradicted).

### C4. Re-election of a lector and of a senior assistant: lector 'bez mogućnosti reizbora', senior assistant re-elected 'isključivo ako postigne stepen trećeg ciklusa' (FW čl. 33 st. 1) vs lector 's mogućnošću ponovnog izbora', senior assistant one re-election with no doctorate condition, art senior assistant on public artistic work (KS čl. 117 st. 1 tač. b, c, d)

- kind `permission_conflict`, scope `entity_vs_state`, severity medium (every lector and senior assistant at the end of
  a period; BIH-0324 high, BIH-0276 medium). Mirrors BIH-0324 (certified, RS lector and senior assistant once, no
  doctorate) and BIH-0276 (certified, USK lector re-elected without limit).
- Norms:
  1. FW čl. 33 st. 1: "viši asistent na period od pet godina s mogućnošću ponovnog izbora isključivo ako postigne stepen trećeg ciklusa;" … "lektor na period od pet godina bez mogućnosti reizbora;"
  2. KS čl. 117 st. 1 tač. b: "viši asistent na period od pet godina s mogućnošću jednog ponovnog izbora u isto zvanje;"
  3. KS čl. 117 st. 1 tač. c: "viši asistent u umjetničko-nastavnom zvanju na period od pet godina sa mogućnošću jednog ponovnog izbora u isto zvanje isključivo ukoliko nakon izbora ostvari javno predstavljene oblike umjetničkog stvaralaštva"
  4. KS čl. 117 st. 1 tač. d: "lektor na period od pet godina s mogućnošću ponovnog izbora"
  5. KS čl. 112 st. 2 tač. b (a senior assistant needs only the second cycle): "viši asistent: završen drugi ciklus studija ili njegov ekvivalent s najmanje 300 ECTS"
  6. FW čl. 33 st. 4: "Akademsko osoblje zaključuje ugovor o radu s visokoškolskom ustanovom na određeno vrijeme, i to na period na koji je izabran."
  7. FW čl. 63 st. 1 (as C1).
- Addressee: the senate electing academic staff (KS čl. 61 st. 1 tač. o, čl. 125 st. 2; FW čl. 16 st. 2).
- Witnesses: (a) a lector elected for five years applies for re-election in the same title: KS allows (with no limit), FW
  bars any re-election. (b) a senior assistant without a doctorate at the end of his five years is re-elected once under
  KS tač. b; FW allows re-election only after the third-cycle degree. (c) a senior assistant in an art-teaching title who
  has shown public artistic work but holds no third-cycle degree: KS tač. c allows, FW does not (FW čl. 33 st. 1 draws no
  line for art titles). Controls: a senior assistant with a doctorate re-elected once (both allow).
- Doubts: binding force; for (c), whether FW's 'stepen trećeg ciklusa' must be read for art titles too (FW čl. 29 asks
  no doctorate for any art title; a certify session may hold FW's senior-assistant clause scientific only). Not claimed:
  the one-re-election cap for a senior assistant with a doctorate (it is the C5 shape and the witness is rare).

### C5. Re-election of a docent, associate professor and college lecturer: 's mogućnošću ponovnog izbora', unlimited (FW čl. 33 st. 1, 3) vs 's mogućnošću jednog ponovnog izbora u isto zvanje' (KS čl. 117 st. 1 tač. e, f, st. 2 tač. b)

- kind `permission_conflict`, scope `entity_vs_state`, severity medium (as BIH-0325, BIH-0703). Mirrors BIH-0325 (RS) and
  BIH-0334 (Brčko, 's mogućnošću jednog ponovnog izbora', certified) and BIH-0703 (ZDK).
- Norms:
  1. FW čl. 33 st. 1: "docent na period od pet godina s mogućnošću ponovnog izbora;" … "vanredni profesor na period od šest godina s mogućnošću ponovnog izbora;"
  2. FW čl. 33 st. 3: "predavač visoke škole na period od pet godina s mogućnošću ponovnog izbora;"
  3. KS čl. 117 st. 1 tač. e: "docent na period od pet godina s mogućnošću jednog ponovnog izbora u isto zvanje;"
  4. KS čl. 117 st. 1 tač. f: "vanredni profesor se bira na period od šest godina s mogućnošću jednog ponovnog izbora u isto zvanje;"
  5. KS čl. 117 st. 2 tač. b: "predavač visoke škole na period od pet godina s mogućnošću jednog ponovnog izbora u isto zvanje;"
  6. KS čl. 127 st. 1 (what follows): "Ukoliko član akademskog osoblja nakon isteka izbornog perioda ne bude izabran u isto ili više zvanje, visokoškolska ustanova/članica će prije otkazivanja ugovora o radu ponuditi članu akademskog osoblja zaključivanje ugovora o radu na poslovima za koje se ne traži izbor u akademsko zvanje"
  7. FW čl. 63 st. 1 (as C1).
- Addressee: the senate (KS čl. 125 st. 2; FW čl. 16 st. 2); KS čl. 160 st. 1 tač. h fines dismissals contrary to the act.
- Witness: a docent elected in 2016 and re-elected in 2021 who in 2026 does not meet the conditions for associate
  professor (KS čl. 112 st. 2 tač. e) applies for election in the same title. KS has used up his one re-election and čl.
  127 st. 1 leads to the end of his contract; FW lets him be re-elected again. Same for an associate professor and a
  college lecturer. Control: the first re-election is allowed by both.
- Reading: KS 'jednog ponovnog izbora' is a cap in its words (clearer than ZDK's 'pravo na jedan reizbor', BIH-0703),
  set against FW's uncounted wording, as BIH-0334 read Brčko's identical words.
- Doubts: binding force only.

### C6. Election to associate or full professor before the end of the period, after two thirds of it (KS čl. 128) vs at least one full election period in the lower title (FW čl. 28)

- kind `permission_conflict`, scope `entity_vs_state`, severity medium (as BIH-0279). Mirrors BIH-0279 (certified, USK
  after 50 %).
- Norms:
  1. FW čl. 28: "vanredni profesor: proveden najmanje jedan izborni period u zvanju docenta" … "redovni profesor: proveden najmanje jedan izborni period u zvanju vanrednog profesora"
  2. KS čl. 128: "Član akademskog osoblja u zvanju docenta i vanrednog profesora ima pravo biti izabran u više zvanje i prije isteka perioda na koji je biran ukoliko je u zvanju na visokoškolskoj ustanovi u kojoj je biran u zvanje proveo dvije trećine izbornog perioda"
  3. KS čl. 112 st. 2 tač. e (the general rule, FW's words): "vanredni profesor: proveden najmanje jedan izborni period u zvanju docenta"
  4. FW čl. 63 st. 1 (as C1).
- Addressee: the senate electing academic staff.
- Witness: a docent elected on 1 October 2022 for five years who by 1 February 2026 (40 of 60 months) has met all
  conditions for associate professor without substitutions and published three further papers in relevant databases
  (čl. 128 tač. a); KS gives him the right to be elected now; FW requires a full period as docent (to 1 October 2027).
  Likewise an associate professor after four of six years (čl. 128 tač. b).
- Priority: within KS, čl. 128 is the special rule to čl. 112 st. 2 tač. e–f (no intra-act pair). Different orders.
- Doubts: binding force; whether 'izborni period' in FW could mean the time actually served (BIH-0279 rejected that
  reading).

### C7. Minimum conditions for associate and full professor (FW čl. 28: a published book, an original professional achievement, mentorship of second-cycle candidates; for a full professor two books and successful mentorship at the second and third cycles) vs substitutes for the book, the mentorship and the achievement (KS čl. 127 st. 2)

- kind `permission_conflict`, scope `entity_vs_state`, severity medium (mirrored findings medium to high: BIH-0277,
  BIH-0278, BIH-0335 medium, BIH-0327 high). Mirrors BIH-0277 (patent instead of book), BIH-0278 and BIH-0335 (papers
  instead of mentorship), BIH-0327 (alternative to mentoring and achievement).
- Norms:
  1. FW čl. 28: "objavljena knjiga i originalni stručni uspjeh kao što je projekat, patent ili originalni metod, sve nakon izbora u zvanje docenta, mentorstvo kandidata za stepen drugog ciklusa;" … "najmanje dvije objavljene knjige, najmanje osam naučnih radova objavljenih u priznatim publikacijama, sve nakon sticanja zvanja vanrednog profesora, te uspješno mentorstvo kandidata za stepen drugog i trećeg ciklusa."
  2. KS čl. 127 st. 2: "U slučaju da kandidat pri izboru u akademsko zvanje nije ispunio neki od sljedećih uslova: objavljena knjiga, mentorstvo ili originalni stručni uspjeh kao što je projekt, patent ili originalni metod, navedeni uslov može biti zamijenjen ispunjavanjem drugih kriterija kako slijedi:"
  3. KS čl. 127 st. 2 tač. a: "knjiga se može zamijeniti s tri dodatna naučna rada objavljena u priznatim publikacijama u relevantnim naučnim bazama ili s tri originalna naučna uspjeha kao što su projekat, patent ili originalni metod;"
  4. KS čl. 127 st. 2 tač. c: "mentorstvo na trećem ciklusu studija se može zamijeniti s jedan dodatna naučna rada objavljena u priznatim publikacijama u relevantnim naučnim bazama dva dodatna mentorstva na drugom ciklusu;"
  5. KS čl. 127 st. 2 tač. d: "mentorstvo na drugom ciklusu studija može se zamijeniti s jednim dodatnim naučnim radom objavljenim u priznatoj publikaciji"
  6. KS čl. 127 st. 2 tač. f: "originalni stručni uspjeh kao što je projekt, patent ili originalni metod se može zamijeniti s dva dodatna naučna rada objavljena u priznatoj publikaciji u relevantnim naučnim bazama ili s objavljenom knjigom."
  7. KS čl. 128 (the act itself treats substitutions as a route to election, excluded only for early election): "ispunio sve uslove za izbor u više akademsko zvanje bez supstitucija u toku prethodnog izbornog perioda"
  8. FW čl. 63 st. 1 (as C1).
- Addressee: the senate electing (KS čl. 125 st. 2).
- Witnesses: (a) a docent with five papers (two indexed), an original method and two successful master's mentorships, but
  no published book, offers three further indexed papers; KS tač. a lets the senate elect him associate professor; FW
  requires 'objavljena knjiga'. (b) an associate professor with all conditions for full professor except a third-cycle
  mentorship offers the substitute of tač. c; KS allows, FW requires successful mentorship at the third cycle. (c) a
  docent with no second-cycle mentorship and one further paper (tač. d). Control: a candidate who meets every FW
  condition (both allow).
- Doubts: (1) binding force. (2) tač. c is printed without a conjunction ('jedan dodatna naučna rada … dva dodatna
  mentorstva'); either reading (paper and two mentorships, or one of them) replaces the third-cycle mentorship, so the
  witness (b) does not depend on it. (3) KS čl. 127 st. 2 has no 'objective reasons' condition (unlike USK, Brčko, TK), so
  it is wider than BIH-0278/0335.

### C8. ECTS of the second cycle, the third cycle and a semester: '60 odnosno 120 … u zbiru s prvim ciklusom nosi 300', '180', 'Jedan semestar studija nosi 30' (FW čl. 5 st. 1–2) vs 'najmanje' each (KS čl. 89 st. 2, 4, čl. 92 st. 1)

- kind `permission_conflict`, scope `entity_vs_state`, severity medium for the second-cycle limb (as BIH-0328), low for
  the semester and third-cycle limbs (as BIH-0329). Mirrors BIH-0328 and BIH-0329 (certified, RS 'najmanje', the same
  words); the parent may record two findings as for RS.
- Norms:
  1. FW čl. 5 st. 1: "traje jednu ili dvije godine, a vrednuje se sa 60 odnosno 120 ECTS bodova, i to tako da u zbiru s prvim ciklusom nosi 300 ECTS bodova" … "treći ciklus vodi do akademskog zvanja doktora ili ekvivalenta, traje tri godine i vrednuje se sa 180 ECTS bodova."
  2. FW čl. 5 st. 2: "Jedan semestar studija nosi 30 ECTS bodova u svakom ciklusu."
  3. KS čl. 89 st. 2: "Drugi ciklus iz člana 88. tačka b) ovog zakona traje jednu ili dvije studijske godine, a vrednuje se sa najmanje 60, odnosno najmanje 120 ECTS bodova i to tako da u zbiru s prvim ciklusom studija nosi najmanje 300 ECTS bodova."
  4. KS čl. 89 st. 4: "Treći ciklus iz člana 88. tačka d) ovog zakona traje tri studijske godine, a vrednuje se sa najmanje 180 ECTS bodova."
  5. KS čl. 92 st. 1: "Jedan semestar studija nosi najmanje 30 ECTS bodova, odnosno najmanje 60 ECTS bodova na nivou studijske godine."
  6. FW čl. 63 st. 1 (as C1).
- Addressees: the senate and councils adopting study programmes (KS čl. 61 st. 1 tač. j, čl. 69 st. 1 tač. g).
- Witnesses: a two-year master's programme of 130 ECTS after a 180-ECTS first cycle (sum 310); a doctoral programme of
  200 ECTS; a semester of 33 ECTS. KS allows each; FW fixes 120/300, 180 and 30.
- Doubts: as BIH-0328/0329 (FW's values read as fixed, not minima). KS čl. 92 st. 3 recognises extra ECTS a student earns
  by his own choices; that is the student's record, not the programme's value, and does not reconcile the programme
  limb. Binding force.

### C9. Integrated studies: the cycle structure allows only the medical-group first cycle 'do 360' (FW čl. 5 st. 1, 3) vs integrated studies of five or six years in any field, 'najmanje 300, odnosno najmanje 360' (KS čl. 89 st. 3, čl. 3 tač. s)

- kind `permission_conflict`, scope `entity_vs_state`, severity low (as BIH-0540, BIH-0667). Mirrors BIH-0540 (RS 'at
  least 360, no ceiling', certified), BIH-0667 (TK 'najmanje 300') and BIH-0773 (HNK other studies exempted).
- Norms:
  1. FW čl. 5 st. 3: "Iz odredbi stava 1. ovog člana izuzima se studij medicinske grupe nauka u prvom ciklusu koji se vrednuje do 360 ECTS bodova."
  2. FW čl. 5 st. 1 (as C8): "i to tako da u zbiru s prvim ciklusom nosi 300 ECTS bodova"
  3. KS čl. 89 st. 3: "Integrisani studij iz člana 88. tačka c) ovog zakona traje traje pet ili šest godina studija, a vrednuje se sa najmanje 300, odnosno najmanje 360 ECTS bodova."
  4. KS čl. 3 tač. s ('integrisani studij'): "znači studij koji traje pet ili šest studijskih godina i vodi do stručnog zvanja magistra, odnosno doktora, a vrednuje se sa 300, odnosno 360 ECTS bodova;"
  5. FW čl. 63 st. 1 (as C1).
- Witnesses: (a) a six-year integrated programme of 360 ECTS outside the medical group (KS limits the integrated study
  to no field): FW allows 300 for the first two cycles and the 360 exception only to the medical group; (b) a six-year
  integrated study of medicine valued at 380 ECTS: KS čl. 89 st. 3 allows ('najmanje 360'), FW caps at 360.
- Doubts: (1) the KS definition (čl. 3 tač. s) fixes 300/360 exactly; a programme of 380 may then not be an 'integrisani
  studij' in the act's sense, which weakens witness (b) (the definition and čl. 89 st. 3 are reconciled by reading
  'najmanje' as idle); witness (a) does not rest on 'najmanje'. (2) Which fields are 'medicinska grupa nauka' (veterinary
  medicine) is open; a non-medical six-year programme is allowed by KS in law whatever exists in fact. (3) Binding force.

### C10. Police entry into a higher education institution: without the approval of the rector, director or a person they authorised no access, save to prevent or stop a crime (FW čl. 23 st. 2–3) vs entry on a valid court order, and on the approval of a dean (KS čl. 11 st. 2)

- kind `permission_conflict`, scope `entity_vs_state`, severity medium (as BIH-0330). Mirrors BIH-0330 (certified, RS
  court-order entry) for limb (a).
- Norms:
  1. FW čl. 23 st. 2: "Bez odobrenja rektora univerziteta, direktora visoke škole ili lica koje su oni ovlastili, policija i drugi organi za gonjenje i sprečavanje krivičnih djela nemaju pristup univerzitetu ili visokoj školi."
  2. FW čl. 23 st. 3: "Izuzetno, s ciljem sprečavanja krivičnog djela ili zaustavljanja izvršenja krivičnog djela mogu se preduzeti neophodne mjere, s tim da se o preduzetim radnjama odmah obavijesti uprava univerziteta, odnosno visoke škole."
  3. KS čl. 11 st. 2: "Bez odobrenja rektora univerziteta, dekana organizacione jedinice, direktora visoke škole ili lica koje su oni posebno ovlastili, policija i drugi organi za gonjenje i sprečavanje krivičnih djela ne smiju ući u objekte i prostore visokoškolskih ustanova, osim u slučaju kada imaju validan sudski nalog."
  4. KS čl. 11 st. 3: "Izuzetno od stava (2) ovog člana, u slučaju krivičnog djela koje je u toku, policija i drugi organi gonjenja mogu preduzeti neophodne mjere"
  5. FW čl. 63 st. 1 (as C1).
- Addressee: police and prosecuting bodies entering KS institutions.
- Witnesses: (a) the cantonal police, on a court order to search a faculty's offices in a bribery investigation over
  examinations already held, enter while the rector refuses approval: KS allows, FW forbids (no crime is being prevented
  or stopped). (b) the police enter a faculty with the dean's approval while the rector has neither approved nor
  authorised the dean: KS names the dean as an approving officer in his own right; FW names the rector, the director or a
  person they authorised.
- Doubts: (1) as BIH-0330: the criminal procedure codes are not in corpus; a reading that the framework cannot bar
  court-ordered measures removes witness (a). (2) For (b), a statute may make every dean a person the rector authorises
  (then both honoured); KS's own words make the dean an independent approver. (3) Binding force. Not claimed: KS st. 3
  ('krivičnog djela koje je u toku') is narrower than FW st. 3 (prevention too); FW's exception is read as lifting its bar,
  not as a permission the canton must grant.

### C11. Composition of a university senate: 'predstavnici akademskog osoblja i studenata' (FW čl. 16 st. 1) vs heads of teaching bases may sit in the senate (KS čl. 60 st. 3–4)

- kind `permission_conflict`, scope `entity_vs_state`, severity low. Same shape as BIH-0323 (RS institute directors,
  candidate), on a plainer witness.
- Norms:
  1. FW čl. 16 st. 1: "Odgovornost za akademska pitanja u visokoškolskoj ustanovi ima senat kao najviše akademsko tijelo koje čine predstavnici akademskog osoblja i studenata."
  2. KS čl. 60 st. 4: "U sastav senata univerziteta mogu ući i rukovodioci nastavnih baza u skladu sa odlukom senata i ugovorom iz člana 86. stav (6) ovog zakona."
  3. KS čl. 86 st. 3 (teaching bases are other institutions): "u obrazovnim i drugim ustanovama koje imaju predviđene kadrovske, prostorne, tehničke i druge mogućnosti za realizaciju nastavnog i istraživačkog procesa"
  4. KS čl. 3 tač. c ('akademsko osoblje', persons elected to titles): "znači lica koja su izabrana u akademska zvanja"
  5. FW čl. 63 st. 1 (as C1).
- Addressee: the senate of a university deciding on its composition (KS čl. 60 st. 4, 6).
- Witness: the director of a hospital that is a teaching base of the Medical Faculty, a physician elected to no academic
  title, joins the senate of the Univerzitet u Sarajevu by its decision and the base contract. He is neither academic
  staff (KS čl. 3 tač. c) nor a student; FW čl. 16 st. 1 composes the senate of those two groups. Control: a head of a base
  who holds an academic title (KS čl. 132 st. 3 allows such persons to be elected and engaged) is academic staff.
- Doubts: (1) as BIH-0323: FW st. 1 may be read as describing the senate, composition left to the statute (st. 5); (2)
  whether a head of a base sits as a representative of anyone; (3) binding force.

### C12. Adoption of the statute: the senate adopts it 'uz prethodno pribavljeno mišljenje upravnog odbora' (FW čl. 12 st. 2, čl. 16 st. 2) vs only after a positive opinion of the board and the Ministry's consent (KS čl. 56 st. 1–2)

- kind `permission_conflict`, scope `entity_vs_state`, severity low. New shape; weaker (see doubts).
- Norms:
  1. FW čl. 12 st. 2: "Statut donosi senat uz prethodno pribavljeno mišljenje upravnog odbora visokoškolske ustanove."
  2. FW čl. 14 st. 2 (the board's role): "daje mišljenje o statutu visokoškolske ustanove"
  3. KS čl. 56 st. 1: "Prijedlog statuta utvrđuje senat uz prethodno pozitivno mišljenje upravnog odbora visokoškolske ustanove."
  4. KS čl. 56 st. 2: "Nakon pribavljanja saglasnosti Ministarstva, senat donosi statut."
  5. KS čl. 56 st. 3 (the Ministry may refuse): "Ministarstvo razmatra i ocjenjuje usklađenost statuta sa zakonom, te je obavezno u roku od 90 dana od prijema prijedloga statuta obavijestiti visokoškolsku ustanovu o davanju ili odbijanju saglasnosti uz obrazloženje."
  6. FW čl. 63 st. 1 (as C1).
- Witness: the board of the Univerzitet u Sarajevu gives a negative opinion on the senate's draft statute (on the
  members' financial powers); under FW the senate, having obtained the opinion, may adopt the statute; under KS it may
  not even fix the proposal. Second limb: the Ministry refuses consent within 90 days; KS bars adoption, FW names no
  consent.
- Doubts: (1) FW may set a minimum procedure only, leaving further steps to the canton (čl. 63 st. 2); an opinion made
  binding is, however, a consent, which FW gives the board nowhere (FW čl. 14 st. 2 'daje mišljenje'). (2) The Ministry's
  consent is a legality check (čl. 56 st. 3 'usklađenost statuta sa zakonom'), which FW čl. 12 st. 3 ('mora biti
  usaglašen s ovim zakonom') may be read to support; this limb is the weaker. (3) Within KS, čl. 61 st. 1 tač. c says only
  'uz prethodno pribavljeno mišljenje upravnog odbora'; st. 1 of čl. 56 is the stricter rule, which honours both (no
  intra-act pair). (4) Binding force.

### C13. Election periods of academic staff extended on request for maternity leave, sick leave over six months, public office 'ili iz drugih opravdanih razloga' (KS čl. 133 st. 1) vs assistant four years without re-election, senior assistant re-elected only with a doctorate, contract for the period of election (FW čl. 33 st. 1, 4)

- kind `permission_conflict`, scope `entity_vs_state`, severity low; weak (doubt 1). Same shape as BIH-0280 (certified,
  USK), BIH-0705 (ZDK, declared emergencies), BIH-0664/0735.
- Norms:
  1. KS čl. 133 st. 1: "Rokovi za izbor u isto ili više zvanje akademskog osoblja produžit će se na lični zahtjev za vrijeme provedeno na porodiljskom odsustvu, bolovanju dužem od šest mjeseci, javnoj funkciji ili iz drugih opravdanih razloga, što se preciznije utvrđuje statutom visokoškolske ustanove."
  2. KS čl. 117 st. 1 tač. a: "asistent na period od četiri godine bez mogućnosti ponovnog izbora u isto zvanje;"
  3. FW čl. 33 st. 1: "asistent na period od četiri godine bez mogućnosti reizbora;"
  4. FW čl. 33 st. 4 (as C4).
  5. FW čl. 63 st. 1 (as C1).
- Witness: an assistant who held a public office for two years of his four-year period asks for the extension; KS čl. 133
  st. 1 extends his time to be elected to a higher title by two years, so he stays an assistant six years; FW fixes four
  years without re-election and ties the contract to the period. The open 'drugi opravdani razlozi' widens it further.
- Doubts: (1) the ZDK reader dropped ZDK čl. 92 st. 1 (periods paused for leave, sick leave, public office) as a
  protection FW does not address, partly because its words reached scientific titles only; KS reaches all academic
  titles and adds an open ground, but maternity and sick leave remain the protective core, and a certify session may hold
  a suspension for absence not to be a longer period (BIH-0280's reading held an extension to be one). The witness uses
  public office for that reason. (2) Binding force. Low priority.

### C14. A lector 'may advance to senior lector' (KS čl. 117 st. 1 tač. d) vs no title other than those the framework provides may be awarded, and the university awards only the six titles listed (FW čl. 6 st. 4, čl. 27 st. 2; KS čl. 111 st. 2)

- kind `permission_conflict`, scope `entity_vs_state` (with the intra-act control KS čl. 111 st. 2), severity low; depends
  on reading 'napredovanje u višeg lektora' as the award of a title.
- Norms:
  1. KS čl. 117 st. 1 tač. d: "mogućnosti napredovanja u višeg lektora uz uslov da objavi tri rada u relevantnim naučnim časopisima"
  2. KS čl. 111 st. 2: "Univerzitet dodjeljuje naučno-nastavna i umjetničko-nastavna zvanja, i to:"
  3. FW čl. 27 st. 2: "Univerzitet dodjeljuje naučnonastavna i umjetnička zvanja, i to:"
  4. FW čl. 6 st. 4: "Osim zvanja koja se dodjeljuju honoris causa (počasni doktorat nauka), ne mogu se dodjeljivati nikakva druga zvanja koja nisu predviđena ovim zakonom, odnosno Pravilnikom o korištenju akademskih titula, te sticanju naučnih i stručnih zvanja."
  5. FW čl. 63 st. 1 (as C1).
- Witness: a lector who has published three papers in relevant journals is advanced to 'viši lektor' under KS tač. d; FW
  lists the university's titles exhaustively (redovni profesor … asistent) and bars titles it does not provide; KS's own
  list (čl. 111 st. 2) has no 'viši lektor' either.
- Doubts: (1) 'napredovanje' may mean a grade or post within the lector title (a matter of the pravilnik o radu), not a
  title; then no collision. (2) FW čl. 6 is about titles earned by completing cycles (the ZDK reader so read st. 4); the
  collision then rests on čl. 27 st. 2 read as closed. (3) Within KS no specialis settles it: tač. d is not written as an
  exception to čl. 111 st. 2. (4) Binding force. The parent may prefer to record the intra-act pair (KS čl. 111 st. 2 / čl.
  117 st. 1 tač. d) instead.

### C15. Founding a university: the founder must enclose proof of accreditation of five study programmes (KS čl. 45 st. 1), which a founder that is not a higher education institution cannot obtain, since accreditation is of an existing institution and its programmes (KS čl. 3 tač. e, čl. 40 st. 2, čl. 53, čl. 78 st. 1, čl. 81 st. 2; FW čl. 49)

- kind `impossible_duty`, scope `intra_act`, severity low (founding a university is rare; the defect bars a class of
  founders čl. 40 st. 2 admits).
- Norms:
  1. KS čl. 45 st. 1 (duty_norm): "Osnivač uz zahtjev za osnivanje nove visokoškolske ustanove mora priložiti … dokaz o akreditaciji pet studijskih programa za univerzitet u skladu sa članom 35. ovog zakona."
  2. KS čl. 40 st. 2 (the scope is non-empty: non-HEI founders admitted): "Osnivač visokoškolske ustanove može biti domaća visokoškolska ustanova registrovana za obavljanje djelatnosti u oblasti obrazovanja, i to nakon registracije u vremenskom trajanju od najmanje pet godina, ustanova registrovana za obavljanje djelatnosti u oblasti obrazovanja, i to nakon registracije u vremenskom trajanju od najmanje 10 godina"
  3. KS čl. 3 tač. e ('akreditacija'): "znači nezavisna vanjska ocjena sistema kvaliteta visokoškolske ustanove"
  4. KS čl. 81 st. 2: "Svaka visokoškolska ustanova obavezna je podnijeti zahtjev za institucionalnu i akreditaciju studijskih programa u skladu s rokovima utvrđenim aktima koje donose Agencija i Ministarstvo."
  5. KS čl. 53: "Visokoškolska ustanova može početi raditi i obavljati djelatnost visokog obrazovanja nakon upisa u Registar iz člana 47. stav (1) ovog zakona."
  6. KS čl. 78 st. 1: "Visokoškolska ustanova kojoj je izdato rješenje o ispunjavanju uvjeta za rad dužna je okončati postupak institucionalne akreditacije najkasnije četiri godine od dobivanja rješenja."
  7. FW čl. 49 (accreditation is of institutions and 'their' programmes): "davanje preporuka o akreditaciji visokoškolskih ustanova, odnosno njihovih studijskih programa"
- Situation: a domestic institution registered for adult education for twelve years, with an orderly financial and
  business history (KS čl. 40 st. 2, second option), applies to the Ministry to found a private university with five
  programmes in three scientific areas (čl. 35 st. 1). Čl. 45 st. 1 requires it to enclose proof that five study
  programmes 'za univerzitet' are accredited. Accreditation is an external evaluation of a higher education institution's
  quality system (čl. 3 tač. e) for which each higher education institution applies (čl. 81 st. 2), and the framework
  speaks of institutions 'odnosno njihovih studijskih programa'. The applicant is no higher education institution and has
  no study programmes; the university does not exist until the Assembly consents (čl. 46), the minister finds the
  conditions met and it is entered in the Registar (čl. 47, 53), and its accreditation follows within four years (čl. 78
  st. 1; one year for a new institution, čl. 49 st. 3). No conduct of the applicant meets the duty. Control: a founder
  that is itself an accredited institution with five accredited programmes (čl. 40 st. 3; čl. 41 st. 1 'postojećih
  studijskih programa na osnivaču') can comply.
- Why not a dead rule: the duty's scope (applications to found a university) is non-empty and has cases that comply (the
  control); only the non-HEI founders admitted by čl. 40 st. 2 are left without compliant conduct.
- Doubts: (1) 'dokaz o akreditaciji' is not said to be domestic; a foreign legal person registered in education (čl. 40 st.
  2, third option) might show foreign programme accreditation, so the witness uses a domestic non-HEI founder. (2) KS čl.
  80 st. 4 calls the institution's own adoption of a new programme 'inicijalna akreditacija'; that is done by an existing
  institution too. (3) A reader may take čl. 45 st. 1 as an implied bar on non-HEI founders founding a university (they
  may found colleges only); that reading turns the impossible duty into an unstated eligibility rule against čl. 40 st. 2's
  words. (4) Whether the Agency's rules allow accrediting a programme before an institution exists is not in corpus; FW
  čl. 49 and the state Pravilnik (čl. 5 st. 2: programmes 'akreditirane visokoškolske ustanove') point the other way.

### C16. Time to complete an election competition: 90 days from the end of the application period, extendable by 30 days (KS čl. 122 st. 1–2) vs a fine if the competition is not completed within six months of its announcement (KS čl. 160 st. 1 tač. f, which cites čl. 122)

- kind `permission_conflict`, scope `intra_act`, severity low (only competitions with an application period over about
  two months).
- Norms:
  1. KS čl. 122 st. 1: "U roku od 90 dana od isteka roka za podnošenje prijava na konkurs članica je obavezna putem nadležnih tijela članice i visokoškolske ustanove okončati započeti postupak izbora u akademsko zvanje."
  2. KS čl. 122 st. 2: "Ako se postupak izbora u akademsko zvanje iz objektivnih razloga nije mogao okončati u roku propisanom u stavu (1) ovog člana, ovaj rok se može produžiti za 30 dana posebnom odlukom vijeća članice."
  3. KS čl. 160 st. 1: "Novčanom kaznom od 1.000 do 5.000 KM kaznit će se za prekršaj visokoškolska ustanova, ako:"
  4. KS čl. 160 st. 1 tač. f: "ne okonča postupak provođenja raspisanog konkursa za izbor u zvanje akademskog osoblja u skladu sa ovim zakonom i statutom, u roku od šest mjeseci od dana raspisivanja konkursa (član 122. ovog zakona);"
  5. KS čl. 122 st. 3 (the application period is left to the statute): "Rokovi u postupku izbora u akademska zvanja iz st. (1) i (2) ovog člana i objektivni razlozi iz stava (2) ovog člana se preciznije uređuju statutom visokoškolske ustanove."
- Witness: a faculty announces a competition on 1 March 2027 with a 75-day application period (to 15 May, the statute
  setting the period); the council, for an objective reason, extends the time by 30 days (čl. 122 st. 2) and the senate
  decides on 10 September (118 days after the period ended, within 90 + 30). Čl. 122 allows it; čl. 160 st. 1 tač. f fines
  the institution, the six months from the announcement having run on 1 September. Control: a 15-day application period
  (90 + 30 days end well within six months).
- Priority: both 2022 text; the penal clause cites čl. 122 for its rule, so no specialis between them; neither is later.
- Doubts: (1) the statute fixes the application period and could keep it short (then the case never arises in that
  institution); the law does not limit it. (2) 'u skladu sa ovim zakonom' in tač. f may be read as importing čl. 122's
  limit with six months as an outer bound only; the words fine any completion after six months. Threshold-shaped: a grid
  over the application period (days) and the extension (0/30) would show the band.

### C17. Who sets tuition at a public institution: the board on the senate's proposal with the Government's prior consent (KS čl. 31 st. 1, 28/25) vs the Government sets the tuition as an element of the enrolment competition (KS čl. 106 st. 4 tač. c, st. 6)

- kind `duty_conflict`, scope `intra_act` (the 28/25 article against an unchanged one), severity medium (every public
  institution every year), but it rests on a doubtful reading (doubt 1).
- Norms:
  1. KS čl. 31 st. 1: "Na prijedlog senata, upravni odbor uz prethodnu saglasnost Vlade, utvrđuje visinu školarine, upisnine i drugih naknada koje su studenti obavezni plaćati za usluge koje visokoškolske ustanove i članice univerziteta pružaju studentima u svim statusima i na svim ciklusima studija."
  2. KS čl. 106 st. 4: "Konkurs za upis studenata na visokoškolsku ustanovu sadrži:" … "c) visinu školarine;"
  3. KS čl. 106 st. 6: "Elemente konkursa iz stava (4) tač. a), b) i c) ovog člana utvrđuje Vlada za javne visokoškolske ustanove."
  4. KS čl. 59 st. 2 tač. k (a third route): "predlaže ministarstvu visinu školarine za sve cikluse studija, vanredne studente i studente strane državljane;"
  5. KS čl. 30 st. 1 (the general rule): "Odluku o visini školarine i drugih naknada u kojima student učestvuje donosi upravni odbor visokoškolske ustanove."
- Situation: the first-year competition of the Univerzitet u Sarajevu for 2026/27. Čl. 106 st. 6 has the Government
  determine the tuition stated in the competition; čl. 31 st. 1 has the board determine it (on the senate's proposal), the
  Government only consenting. If the Government sets an amount the board has not adopted, the board's power under čl. 31
  is displaced; if the board sets it and the Government only consents, the Government has not 'utvrdila' the element.
- Priority: 28/25 re-enacted čl. 31 (lex posterior inside one act is not applied to an amended article against an
  unchanged one, as the `amendment` scope says); both are about public institutions, neither more special.
- Doubts: (1) the reconciling reading: the Government's decision on the competition elements is the same act as its
  consent, so it can only adopt the board's amount or refuse (then no amount is set) and both are honoured; this reading
  is natural and may well dissolve the candidate. (2) čl. 59 st. 2 tač. k (a proposal to the Ministry) fits either
  reading. Dropped against it: čl. 30 st. 1 (čl. 31 is the special rule for public institutions), čl. 26 st. 6 (price list
  and fees with the Government's consent: cumulative with čl. 31).

### C18. Who dismisses a dean early: the rector, on the council's proposal, his decision final (KS čl. 70 st. 2, 6) vs the council decides the dismissal, its decision final, and appoints an acting dean at the same session (KS čl. 74 st. 2, 6–8, čl. 69 st. 1 tač. d)

- kind `duty_conflict`, scope `intra_act`, severity low; rests on reading čl. 70 st. 2 as giving the rector the decision
  (doubt 1).
- Norms:
  1. KS čl. 70 st. 2: "Dekana imenuje i razrješava rektor univerziteta na prijedlog vijeća članice univerziteta, po proceduri utvrđenoj ovim zakonom i statutom univerziteta."
  2. KS čl. 70 st. 6: "Odluka rektora univerziteta o imenovanju, odnosno razrješenju dekana je konačna"
  3. KS čl. 74 st. 2: "Vijeće članice donosi odluku o razrješenju dekana/direktora i prije isteka perioda na koji je imenovan:"
  4. KS čl. 74 st. 7: "Odluka vijeća članice je konačna i protiv iste se može pokrenuti parnični postupak pred nadležnim sudom u Sarajevu u roku od 30 dana od dana prijema odluke."
  5. KS čl. 74 st. 8: "Na istoj sjednici vijeća članice, nakon donošenja odluke o razrješenju, donosi se odluka o imenovanju vršioca dužnosti dekana/direktora"
  6. KS čl. 69 st. 1 tač. d: "bira i razrješava dekana/direktora i prodekane;"
  7. KS čl. 74 st. 3 tač. d (the rector only proposes to the council): "rektor;"
- Situation: the council of a faculty votes by a majority of all members to dismiss the dean for absence over three
  months (čl. 74 st. 2 tač. d, st. 6). Under čl. 74 st. 7–8 that decision is final, the mandate ends (čl. 74 st. 1 tač. c)
  and the council appoints an acting dean at once. Under čl. 70 st. 2 and 6 the dismissal is the rector's act, the
  council's vote a proposal; a rector who finds the ground unproven may decline, and his decision is final. One dismissal,
  two bodies each with the final word.
- Doubts: (1) the composite reading: as čl. 72 st. 4–6 do for the appointment (the council elects, the rector signs the
  rješenje, may refuse with reasons, the senate decides finally), čl. 70 st. 2 ('po proceduri utvrđenoj ovim zakonom')
  may make the rector's act the formal execution of the council's decision; then both are honoured whenever the rector
  signs. What remains is that no rule says what happens if he does not (no counterpart of čl. 72 st. 5–6 for dismissal) and
  that two decisions are separately actionable (čl. 70 st. 6, čl. 74 st. 7). (2) čl. 71 st. 13 leaves the conditions of
  dismissal to the statute, which may supply the procedure. FW does not regulate deans (no entity_vs_state pair).

## 3. Earlier leads, each dispositioned (`mh-220-ks-education.md`, "Zakon o visokom obrazovanju (36/22, 28/25)")

| Lead | Disposition | Reason |
|---|---|---|
| čl. 22 st. 4 (reports on the cantonal Strategy on the institution's website) | dropped | Passive, addressee unclear (the Ministry's team reports to the Government, st. 1); an institution can publish reports it obtains; nothing makes compliance impossible; likely copied from čl. 23 st. 6. Not a conflict. |
| čl. 3 tač. aaa vs čl. 31 st. 4 (28/25) and st. 9 | dropped | Both change the status at the second renewal of the same year ('drugi put' / 'drugi put zaredom'); they part only for a non-consecutive second renewal, possible only after a pause (mirovanje), and there čl. 31 st. 4 is both the special rule (exempt categories of st. 3) and the later one. čl. 31 st. 5 ('bez mogućnosti da ovaj status izgubi') expressly overrides tač. aaa for persons with full disability. Against FW čl. 41 st. 2 (BIH-0669 shape): section 4. |
| čl. 26 st. 5 (gazette lists of the FBiH budget and treasury laws as of 2022) | not recorded | Citations only; the laws are not in corpus. |
| čl. 32 st. 6 cites 'člana 31. st. (3) i (4)' after 28/25 | mechanical | After 28/25 st. 4 is the loss of the exemption and full disability is st. 5; the 2022 wording of čl. 31 is not in corpus (the MH-220 reader read st. 4 as the disability exemption), so the shift is an amendment regression for the lint, not a finding. |
| Tuition: čl. 30 st. 1, čl. 31 st. 1 (28/25), čl. 59 st. 2 tač. k (and čl. 106 st. 6, čl. 26 st. 6) | candidate C17 (čl. 31 st. 1 / čl. 106 st. 6); rest dropped | čl. 30 st. 1 yields to čl. 31 (public institutions); čl. 59 tač. k is a proposal, compatible with either route; čl. 26 st. 6 is cumulative. |
| čl. 39 tač. b (the institution 'utvrđuje Strategiju razvoja visokog obrazovanja Kantona Sarajevo') vs čl. 3 tač. ggg, čl. 21 st. 6 (Assembly) | dropped (mechanical slip) | The list is introduced by 'U skladu sa zakonom', which subordinates the power to čl. 21 (the Ministry prepares, the Government consents, the Assembly adopts; institutions are consulted, st. 3); the drafter meant the institution's own strategy (čl. 23). No situation where the institution's act is the cantonal Strategy. |
| čl. 31 st. 9 cites 'člana 3. tačka aaa)' | dropped | čl. 3 has tač. aaa ('redovni student'); the reference resolves. |
| čl. 47 st. 4 'Registar iz stava (2)' | mechanical | The Registar is set up in st. 1. |
| čl. 48 st. 1 Pravilnik 36/14 vs čl. 41 st. 5, čl. 179 st. 1 tač. d | mechanical | čl. 48 st. 1 gives the title of the new rulebook (čl. 41 st. 5) with the gazette number of the old one, which čl. 179 st. 1 tač. d repeals on the same day (under another title); a citation slip, not an impossible duty (the Ministry supervises the conditions of čl. 47–49 either way). |
| Remedies: čl. 59 st. 5 'spor', čl. 61 st. 3 'parnični postupak', čl. 41 st. 4, 42 st. 5, 47 st. 3 'upravni spor' | dropped | Different decisions: acts of the Government and the Ministry (administrative: upravni spor) and decisions of the institution's bodies (civil suit; 'spor pred nadležnim sudom' is the generic word, as FW čl. 35). No decision is given two remedies; deadlines agree (30 days). |
| čl. 50 st. 4 (expert commission proposed by the 'Vijeće organizacione jedinice' for a unit being founded) | dropped | No express duty to appoint a commission; for a department (odsjek) the member's council exists; for a new member the proposing unit is a reading question. Not an impossible duty on the words. |
| Who dismisses the dean: čl. 70 st. 2 vs čl. 69 st. 1 tač. d, čl. 72, čl. 74 | candidate C18 | For the appointment čl. 72 st. 4–6 reconciles; for the dismissal no such rule. |
| čl. 72 st. 6 'Izuzetno od stava (4)' | mechanical | The duty to sign is st. 5. |
| čl. 89 st. 2 (60 ECTS second cycle after a 180-ECTS first cycle cannot reach 300) | dropped as impossible duty / dead rule; candidate C8 against FW | The sum condition sorts the combinations: the one-year (60) second cycle follows a four-year (240) first cycle, the two-year (120) a three-year (180) one. No norm requires a 180 + 60 programme; the condition is a design and admission constraint that can always be met (both pairs have cases). The 'najmanje' wording against FW čl. 5 is C8. |
| čl. 74 st. 1 tač. d (incompatible function 'u skladu sa članom 15. stav (2)'), čl. 63 st. 12, čl. 64 st. 1 tač. d | dropped | Consistent: čl. 15 st. 2 lists the offices for rector, director, deans, vice-rectors and vice-deans; čl. 63 st. 12 adds union leadership, already in čl. 15 st. 2; čl. 64 st. 1 tač. d needs no reference. |
| čl. 83 st. 5 cites the state Zakon o zaštiti ličnih podataka 49/06, 76/11, 89/11 | not used | Not in corpus; whether it was replaced cannot be checked here. |
| čl. 82 st. 6, 83 st. 4, 93 st. 5 (deadlines from 2022 entry into force) | dropped | The 2022 text's own transitional time limits in permanent articles, addressed to the institutions existing then (as the ZDK reader read ZDK čl. 70 st. 7, 72 st. 8); not the BIH-0556 pattern: no amending law wrote or moved them (28/25 adds no period counted from entry into force). |
| Student bodies: 'studentski parlament' (čl. 63 st. 8), 'vijeće studenta, odnosno studentska asocijacija' (čl. 68 st. 4), 'vijeće studenata, odnosno asocijacija članice' (čl. 72 st. 7) | mechanical (terminology) | No definition of these names in one scope (čl. 3 tač. uu defines the generic 'predstavničko tijelo studenata'); the student parliament is governed by the KS Zakon o studentskom organizovanju (čl. 29), not in corpus. No definition_defect. |
| Printing slips (čl. 63 st. 3, 66 st. 2, 68 st. 7, 72 st. 2, 87, 93 st. 2, 3, 10, 94 st. 2, 89 st. 3) | mechanical | Section 6. |
| čl. 124 st. 1, 3 and čl. 126 tač. e (30 days for the report, publication seven days before the session, on the agenda within 30 days of the commission's appointment) | dropped (joint-compliance lead for the parent) | The dean's duty in tač. e is to put the report on the agenda by day 30, not to hold the session by then: a report delivered on day 30 is put on the agenda and published that day, and the session held seven or more days later honours all three. Impossible only if 'uvrstiti u dnevni red … u roku od 30 dana' is read as 'hold the session by day 30'; the words do not say so. |
| čl. 117 st. 1 tač. d 'viši lektor' | candidate C14 | |
| čl. 112 st. 2 tač. d / čl. 114 st. 1 tač. c (college professor needs more indexed papers than a docent) | dropped | Different titles at different institutions; a legislative choice. |
| čl. 127 st. 2 tač. c (no conjunction between the paper and the two mentorships) | mechanical (drafting); used in C7 | Both readings replace the third-cycle mentorship. |
| čl. 116 st. 2 vs čl. 61 st. 1 tač. f (binding opinion of the Savjet; 'isključivo na prijedlog' of the councils) | dropped | Cumulative: council proposal, Savjet opinion (čl. 19), senate adoption; if the opinion demands a change, the councils propose again. A conduct honours both. |
| čl. 97 st. 8 (no period for 51–100 students) | dropped as gap (grid lead) | The outer limit 'a najkasnije do 4 dana prije novog termina za polaganje ispita' governs every case, and the statute fills the rest (čl. 97 st. 5); an outcome exists. The bands (≤ 50: 5 working days; > 100: 8; 51–100: only the outer limit) are listed in section 5 for the parent's grid. |
| čl. 160 st. 1 tač. e cites čl. 79 | mechanical | čl. 79 is the accreditation request; the diploma rule is elsewhere (čl. 103). |
| čl. 160 st. 1 tač. h cites čl. 132 and 134 | mechanical | čl. 134 has no rule on terminating contracts. |
| čl. 160 st. 1 tač. c cites čl. 52 for name and seat | dropped | čl. 52 st. 2 covers them ('promijeniti naziv i sjedište'). |
| čl. 160 st. 1 tač. f (six months) vs čl. 122 | candidate C16 | |
| čl. 139 st. 1 cites ZOR as '26/16 i 89/18' | not recorded | Stale citation; ZOR čl. 1 and the cited subject (ZOR čl. 56, 73, 74) read; no collision. |
| čl. 147 st. 2 (ethics council within 30 days of entry into force), čl. 149 st. 2 | dropped | As čl. 82 st. 6 above. |
| čl. 170 (theological faculties keep legal personality) vs čl. 161 st. 4, 163, 165 st. 6 | dropped (heading/text mismatch mechanical) | čl. 170 is the special rule for theological faculties; FW čl. 65 excludes theological faculties from FW, so no FW čl. 20 pair. |
| čl. 157 st. 3–4 'Registar akreditovanih visokoškolskih ustanova' vs čl. 47 'Registar visokoškolskih ustanova' | dropped (naming; flag) | Read as the cantonal register under its old name (čl. 79 st. 3 still names the cantonal 'registar akreditovanih visokoškolskih ustanova na području Kantona Sarajevo'). If the state register were meant, the minister's deletion 'po službenoj dužnosti' would be an act FW čl. 49 ('vođenje državnog registra akreditiranih visokoškolskih ustanova') and the state Pravilnik (čl. 2, 8 st. 3, 11) give the Agency; the words do not say 'državni'. |

## 4. Considered and dropped

- Specialis within the act (no pair; recorded against FW where the special rule departs from it): čl. 30 st. 1 / čl. 31;
  čl. 63 st. 6 (vice-rector a professor) / st. 8 (student vice-rector); čl. 69 st. 1 tač. d / čl. 72 st. 7 (student
  vice-dean); čl. 112 st. 2 tač. e–f / čl. 127 st. 2, čl. 128; čl. 117 st. 1 tač. a / čl. 133 st. 1; čl. 59 st. 2 tač. l /
  čl. 162 st. 4 (the senate of the Univerzitet u Sarajevu founds and abolishes members: Dio deseti is headed 'Posebne
  odredbe za Univerzitet u Sarajevu'); čl. 3 tač. aaa / čl. 31 st. 4–5; čl. 3 tač. s / čl. 89 st. 3 (noted in C9).
- čl. 3 tač. aaa vs FW čl. 41 st. 2 (BIH-0669, BIH-0740 shape): KS changes the status to 'redovni samofinansirajući' at the
  second renewal; FW ends full-time status when the student has renewed twice and still does not qualify (BIH-0669's
  reading: after the second renewal). KS gives no third renewal, so FW's end can apply; no permission against it. A
  conflict only on the reading that FW ends the status at the moment of the second renewal; not proposed.
- čl. 41 st. 4 (the Government's decision 'konačna') vs čl. 45 st. 3–4, čl. 46 st. 1 (the Assembly's 'konačnu odluku'):
  'konačna' in the administrative sense (no appeal) for the Government's act, which is final when negative (čl. 45 st. 4);
  a positive one goes on to the Assembly. Both honoured.
- čl. 49 st. 3 (institutional accreditation within one year, new institutions) vs čl. 78 st. 1 (completed within four years
  of the rješenje): the same duty with two time limits; accrediting within one year honours both, and čl. 78 grants no
  permission to wait. Not a conflict; a grid lead (section 5).
- čl. 48 st. 2 (Ministry's time limit ≤ 90 days) vs čl. 157 st. 1 (inspection's 'primjeren rok'): different procedures
  (the Ministry's supervision under the registration rulebook, the inspection's findings), as the ZDK reader held for ZDK
  čl. 26/35.
- čl. 40 st. 2, 4, 5 (founders: 5 or 10 years of registration, a foreign university 20 years, a college founder 10 years'
  experience): permissions in different words; st. 4 is the special rule for foreign universities, st. 5 for colleges; a
  founder qualifying under one is not barred by another. Grid lead (triage group čl. 40/period).
- čl. 50 st. 1, čl. 59 st. 2 tač. l, čl. 61 st. 1 tač. h, čl. 162 st. 4 (founding members) vs FW čl. 16 st. 2 (senate's
  initiative to the board): FW does not say who decides; Ministry approval and Government and founder consent are
  cumulative steps.
- čl. 60 st. 5 (students from 'svakog ciklusa studija') at a college: FW's words, ambiguous for a first-cycle-only college;
  no 'sva tri' (no BIH-0707 shape). čl. 68 st. 4 says 'sa svih ciklusa studija koji se organizuju na visokoškolskoj ustanovi'.
- čl. 58 st. 1–3, 11 vs FW čl. 15 st. 1: 11 = 4 founder + 7 senate (4/11 ≥ 1/3), college 7 = 3 + 4 (3/7 ≥ 1/3). Board
  re-appointment 'još jednog izbora': FW silent. Senate's selection procedure left to the statute (čl. 58 st. 5): FW's
  'javnog konkursa' not contradicted.
- FW čl. 18 st. 1 ('na osnovu javnog konkursa') vs KS čl. 63 st. 1 (statute governs the manner): silence, not a collision.
- čl. 61 st. 1 tač. j (the university senate 'daje saglasnost na prijedlog' of the councils for study programmes; the
  college senate 'donosi') vs FW čl. 16 st. 2 ('donosi nastavne planove i nastavne programe'), the BIH-0797 shape: in KS
  no other body adopts the programmes (the council only proposes, čl. 69 st. 1 tač. g); the senate's consent is the final
  act. Not proposed; the parent may compare with BIH-0797, where the units' councils adopt.
- čl. 85 st. 1, 3–5, čl. 178 (associated members: institutions 'u sastavu univerziteta', possibly colleges teaching all
  cycles) vs FW čl. 20 st. 2 (BIH-0566 shape) and čl. 36 st. 2 / FW čl. 10 st. 3: associated members are contract-linked
  institutions (st. 5), not units of the university's organisational structure; the university's senate does their
  academic work (st. 4) and awards the degrees. čl. 161–165 (members' ID numbers, court register, limited powers in legal
  transactions): FW čl. 20 st. 3 lets the statute give units financial powers and market presence. Not proposed.
- čl. 132 st. 3 (persons at teaching bases or in public office elected and engaged without an employment contract) vs FW
  čl. 33 st. 4: FW fixes the term of the contract staff conclude, not a duty to employ every elected person (FW čl. 30 st.
  2, 31 st. 2 let persons elected elsewhere teach); BIH-0366 (rejected) and BIH-0793 are other shapes.
- čl. 136, 137 st. 1–4 (engagement without competition) vs FW čl. 34: engagement is not election (as the ZDK reader).
  čl. 137 st. 5 (employing an exceptional person 'kao akademsko osoblje') does not dispense with the competition (contrast
  st. 1 'bez raspisivanja konkursa'); čl. 132 st. 1 still applies.
- čl. 120 st. 3 (emeritus 'po automatizmu' for ANUBiH members) vs FW čl. 16 st. 2: awarded by the institution under its
  statute; no conflict.
- čl. 116 st. 2, čl. 19 (binding opinion of the Ministry's Savjet on the election guidelines) vs FW čl. 21 st. 1, 22, 34:
  FW čl. 34 lets the law set election criteria; an opinion on guidelines is not interference in teaching or research.
- čl. 77 (annulment of diplomas issued without the exams) vs FW čl. 55 st. 1: nullity of an act issued in breach of the law
  is not revocation (as mh-167, mh-176). čl. 76 st. 3 (Ministry's rulebook on public documents) vs FW čl. 50 (Agency's
  instruction on diplomas): both can be followed. čl. 102 st. 2 (minister's rulebook on titles) vs FW čl. 6 st. 4–5: as
  ZDK, a competence question at most. čl. 82 vs FW čl. 45: FW does not say who recognises. čl. 76 st. 4, 94 st. 5, 103
  st. 5 (languages) vs FW čl. 22: compatible.
- čl. 80 st. 4 ('Inicijalnu akreditaciju vrši visokoškolska ustanova') vs čl. 3 tač. e ('nezavisna vanjska ocjena'): not a
  second definition of 'akreditacija' but a separate compound used once; no unsatisfiable definition set. Vs FW čl. 53 st.
  1: KS does not let degrees be awarded on it.
- čl. 31 st. 5, čl. 101 st. 2 tač. a ('položilo prijemni ispit' for persons with disability) where a programme holds no
  entrance exam (čl. 106 st. 2 'može'): not a dead rule (programmes with exams exist); read 'where one is held'.
- čl. 31 st. 3 (exemption until age 26) vs čl. 13 st. 2 (access not limited by 'broja godina'): an exemption from tuition is
  not access.
- čl. 11 st. 3 (crime in progress) narrower than FW čl. 23 st. 3: noted in C10, not claimed.
- čl. 135 (employment to 65, a full professor up to two more academic years) vs ZOR čl. 94 tač. c–d (65 and 15 years of
  insurance, or 40 years of insurance, 'ako se poslodavac i radnik drugačije ne dogovore'): ZOR čl. 1 yields ('ako drugim
  zakonom … nije drugačije određeno') and KS čl. 142 st. 1 applies ZOR 'ako ovim zakonom nije drugačije uređeno': express
  clauses on both sides. čl. 141 st. 3 (termination for false documents) vs ZOR: the same clauses. čl. 135 vs FW čl. 33 st.
  1–2 ('redovni profesor trajno'): an age limit of employment is not a period of election.
- čl. 175 st. 5, 11 (pre-Bologna studies until 30.09.2028, 28/25) vs FW čl. 59 st. 3: above FW's floor. čl. 176 (staff
  elected under the replaced law keep its conditions for one period): the 33/17 law is not in corpus.
- čl. 97 st. 8 internal (5 working days vs 'najkasnije do 4 dana prije novog termina'): the institution fixes the exam
  terms (čl. 97 st. 3, čl. 98 st. 2), so it can always schedule so both are met.
- čl. 121 st. 2 with čl. 122 (procedure started four months before the period ends may finish after it): no rule collides;
  čl. 127 st. 1 and čl. 133 cover the staff member.
- čl. 112–115 vs FW čl. 28–31: equal or stricter (KS adds grades, counts, indexed papers, a doctorate for college professor
  and a second cycle for art docents), except the substitutions (C7) and the early election (C6). čl. 117 st. 1 tač. a, g,
  h and st. 2 tač. a, c: FW's periods. čl. 119 st. 1 = FW čl. 32.
- čl. 22 st. 4, čl. 39 tač. b, čl. 50 st. 4: section 3.
- KS primary and secondary education act: čl. 61 st. 3 (external matura when valorised towards higher education) and čl. 42
  st. 2 (teaching practice agreements) meet KS čl. 13 and čl. 86 without collision.

## 5. Techniques

- **semantic**: every article read and compared within the act and against FW article by article: definitions and scope
  (čl. 1–4 / FW čl. 1–6), access (čl. 13, 105 / FW čl. 7–8), institutions (čl. 33–39 / FW čl. 10–11, 19, 22), founding,
  register and accreditation (čl. 40–54, 78–81 / FW čl. 48–49, state Pravilnik, Odluka), statute (čl. 55–56 / FW čl. 12,
  24–25, 38), bodies (čl. 57–74 / FW čl. 13–18), documents (čl. 75–77, 102–104 / FW čl. 50, 53–55), cycles and ECTS (čl.
  88–101 / FW čl. 5–6), students (čl. 105–110 / FW čl. 36–41), titles, conditions, periods, competitions, employment (čl.
  111–146 / FW čl. 27–35), police entry (čl. 11 / FW čl. 23), supervision and penalties (čl. 155–160), the Univerzitet u
  Sarajevu (čl. 161–170 / FW čl. 20, 65), transitional (čl. 171–180 / FW čl. 56–64); 28/25's čl. 31, 172a, 175 st. 5, 11
  against the unchanged articles (čl. 3 tač. aaa, ddd, čl. 26 st. 6, 30, 32 st. 6, 59 st. 2 tač. k, 106 st. 6). Results:
  C1–C14, C16–C18; drops in sections 3–4.
- **dead_rule**: every rule's conditions read; none can never hold together. čl. 89 st. 2 (the 300 sum) has cases for both
  durations (section 3); čl. 31 st. 5 / 101 st. 2 tač. a have cases; čl. 117 st. 1 tač. d is a permission whose object may
  not exist (C14, a conflict, not a dead rule: its conditions can hold).
- **impossible_duty**: C15 (čl. 45 st. 1). BIH-0556 pattern searched: 28/25 inserts no period counted from 'stupanja na
  snagu ovog zakona' (čl. 31 st. 7 '30. septembra', st. 10 '30 dana prije početka upisa', čl. 172a st. 2 'na period od
  jedne godine', čl. 175 st. 5, 11 '30.09.2028'); 28/25 moved the 2025 dates before they ran out (in force about 25. 7.
  2025). The 2022 periods from entry into force (čl. 82 st. 6, 83 st. 4, 93 st. 5, 147 st. 2, 171–173) are the base text's
  own (section 3). čl. 124 / 126 tač. e: joint compliance possible (section 3). čl. 22 st. 4, čl. 50 st. 4: no express duty
  shown impossible. čl. 48 st. 1 (a repealed rulebook): mechanical.
- **definition_defect**: `python3 scripts/corpus/definitions.py corpus/canton-sarajevo/zakon-o-visokom-obrazovanju
  corpus/canton-sarajevo/zakon-o-odgoju-i-obrazovanju-u-osnovnoj-i-srednjoj-skoli-u-kantonu-sarajevo` (output
  `$TMPDIR/mh221/definitions.txt`): 48 definitions for this act (čl. 3 a–cccc, čl. 4, 9, 10, 12, 76 st. 2, 81 st. 1, 150),
  no same-term pairs in one scope for it. Circles answered by reading: C3 (akademija → organizaciona jedinica → članica →
  fakultet / institut → …): genus-and-species recursion over the units the statute sets up (tač. ss 'što se utvrđuje
  statutom'); the least meaning is the list of units each statute names, which the act plainly means; harmless.
  'institut' (tač. p, a member) and 'institut/zavod pri članici' (tač. r, a sub-unit) are two terms. čl. 161 st. 4 lists
  the Univerzitet u Sarajevu's members (Rektorat included) in a narrower scope. C4 (akreditacija mentions 'kriterija za
  akreditaciju'): the criteria are external (Agency, ESG); harmless; čl. 80 st. 4 'inicijalna akreditacija' is a separate
  compound (section 4). C5 (dodatak diplomi is a 'javna isprava'; čl. 76 st. 2 lists it): a listing, harmless. C6
  (Autonomija 'obuhvata naročito'): an open list, harmless. Also read: tač. aaa (a definition with a normative sentence;
  section 3), tač. s (C9 doubt), tač. e (C15), tač. c (C11), tač. ggg (section 3), tač. ddd with čl. 172a (the Government
  adopts the Normativi; consistent with čl. 26 st. 2, 32 st. 3–5, 41 st. 1). None recorded.
- **gap**: express domain, čl. 1 st. 1 ('Ovim zakonom utvrđuju se sistem, djelatnost, vrste i principi visokog
  obrazovanja; … nadzor organa Kantona Sarajevo nad radom visokoškolskih ustanova i druga pitanja od značaja za visoko
  obrazovanje u Kantonu Sarajevo'). Matters read for an outcome: exam results for 51–100 students (čl. 97 st. 8: the outer
  limit and the statute, st. 5); the dean's dismissal if the rector does not act (čl. 71 st. 13, statute; C18); who adopts
  university study programmes (senate consent, čl. 61 st. 1 tač. j); the senate's procedure for the rector (čl. 63 st. 1,
  11, 64 st. 6, statute); employment matters (ZOR subsidiarily, čl. 139 st. 2, 142 st. 1, 144 st. 1); correction of
  diplomas (ZUP, čl. 77 st. 3). None proposed.
- **temporal_scope**: 36/22 published 8. 9. 2022, in force 16. 9. 2022 (eighth day, čl. 180; reckoned); 28/25 published
  17. 7. 2025, in force on the eighth day (its čl. 4, meta; reckoned 25. 7. 2025). One version read. C17 is the only pair
  across the two laws (čl. 31 of 28/25, which re-enacted the same allocation, against čl. 106 st. 6 of 36/22); the 2022
  čl. 31 is not in corpus, so whether the pair existed before 28/25 cannot be checked. čl. 175 st. 5, 11: 2025 dates
  replaced by 2028 before they ran out. čl. 179 repeals the 33/17 law and five rulebooks on 16. 9. 2022; čl. 179 st. 2
  keeps acts made under them until new bylaws (čl. 172: within a year). FW 2007/2009; posterior does not cross orders.
  Spent transitional articles: čl. 82 st. 6, 83 st. 4, 93 st. 5, 147 st. 2, 171–173, 177 (bodies elected under 33/17 serve
  out their mandates).
- **joint_compliance** (by reading; the parent runs the tools): board čl. 58 st. 1–3, 6–9, 11–13 (11 = 4 + 6 + 1 student;
  chair from the founder's members, deputy from the senate's; senate members, rector, vice-rectors, deans, directors,
  vice-deans excluded; no member of another organ; ≥ 1/3 resident in BiH (≥ 4 of 11, ≥ 3 of 7); gender balance):
  satisfiable. Senate čl. 60 st. 3–5, 7 (students ≥ 15 % from each cycle and every grouping of sciences and arts):
  satisfiable with enough seats (statute fixes the number, st. 6). Council čl. 68 st. 2–5, 7 (all docents and professors;
  representatives of associates, non-teaching staff, students; the student vice-dean and one student from each cycle;
  part-time base teachers ≤ 1/3): satisfiable. Ethics council čl. 149 st. 1, 5–6; ethics committee čl. 153 st. 3–5 (one
  student at least; each member elects its own members of a joint committee); Savjet čl. 17 st. 1, 3, čl. 18 st. 5;
  election commission čl. 123 st. 2–5 (≥ 3 teachers, majority from the narrower field, same or higher title; associates'
  commission docent and up). All satisfiable; no tool run. Deadline chain čl. 124 st. 1, 3, čl. 126 tač. b–f: satisfiable
  (section 3).
- **Grid-shaped provisions** (for the parent's threshold_grid / finite_case work; measure, values):
  - čl. 31 st. 3 (age < 26), st. 6–8 (share 20 %; list size n ≤ 5 → 1, 6–10 → 2, otherwise ⌈0.2 n⌉, ties all exempt):
    the bands agree with the rounding rule for every n checked by hand (n = 1–12); st. 7 (30 September), st. 10 (≥ 30
    days before enrolment). Finite-case lead: who is exempt (st. 3 categories, st. 5, st. 6) and who loses it (st. 4, čl.
    3 tač. aaa).
  - čl. 40 st. 2–5 (founder registration 5 / 10 years, foreign university 20, college founder 10 years' experience), čl. 46
    st. 2 (5 years), čl. 45 st. 1 (20,000 KM; guarantee 500,000–1,000,000 KM; five programmes), čl. 50 st. 2 (10,000 KM).
  - čl. 48 st. 2 (≤ 90 days), čl. 49 st. 1 (6 months), st. 3 (1 year) vs čl. 78 st. 1 (4 years), čl. 79 st. 1 (≥ 6 months
    before the accreditation ends), čl. 56 st. 3–4 (90 days, tacit consent).
  - čl. 58 st. 1–3, 10–11 vs FW čl. 15 (members 7–11; founder share ≥ 1/3; term 4 years, students 1 year) → C3.
  - čl. 60 st. 5 (students ≥ 15 %) = FW čl. 16 st. 4; čl. 68 st. 5 (≤ 1/3); čl. 162 st. 4 (2/3 of all senate members).
  - čl. 63 st. 5, čl. 70 st. 3, čl. 175 st. 13–14 (mandates: 4 years, one more; no third consecutive) vs FW čl. 18 st. 5 → C1.
  - čl. 64 st. 2 tač. d, čl. 74 st. 2 tač. d (absence > 3 months), čl. 64 st. 4, čl. 74 st. 4 (15 days), čl. 64 st. 5, čl.
    74 st. 5 (7 days), čl. 74 st. 8 (acting dean ≤ 6 months), čl. 72 st. 5 (7 days).
  - čl. 89 st. 1–4, čl. 92 st. 1–2, čl. 91 st. 3–5 (ECTS: 180/240, ≥ 60/120 with sum ≥ 300, 300/360, ≥ 180; semester ≥ 30;
    1 ECTS = 25–30 hours; stručni studij 60–120, specialist ≥ 60, non-cyclic ≤ 60) vs FW čl. 5 → C8, C9; čl. 100 st. 1 (12
    ECTS or two subjects), st. 4 (≤ 30 ECTS per semester), čl. 175 st. 7 (60 ECTS recognised).
  - čl. 94 st. 4 (≥ 75 % live practical teaching), čl. 96 st. 3 (≥ 60 days), st. 4 (15 weeks), st. 6 (≤ 8 weeks), čl. 97
    st. 2 (≥ 50 % continuous), st. 7 (55 %), st. 8 (students ≤ 50: 5 working days; > 100: 8 working days; 51–100: none;
    all: ≥ 4 days before the next term), čl. 98 st. 2 (1–4 attempts a year).
  - čl. 106 st. 1 (≥ 60 days before the study year), čl. 30 st. 2 (≥ 7 days before the competition), čl. 108 st. 6 (≤ 20
    hours, ≤ 5 days a week).
  - čl. 112 st. 2, čl. 113 st. 2, čl. 114, 115 (counts of papers, books, mentorships, grades 8 / 3,5, 240 / 300 ECTS), čl.
    127 st. 2 (substitution rates), čl. 128 (2/3 of the period; +3 / +4 papers) vs FW čl. 28–31 → C6, C7.
  - čl. 117 (periods 4 / 5 / 6 years, re-elections 0 / 1 / unlimited, permanent) vs FW čl. 33 → C4, C5; čl. 133 st. 1
    (sick leave > 6 months) → C13; čl. 134 st. 2 (7-year cycles, 3 papers or one book), čl. 135 (65 years, + 2 academic
    years) vs ZOR čl. 94 tač. c–d; čl. 138 (2 / 4 semesters), čl. 139 st. 3 (≥ 2 years).
  - čl. 121 st. 2 (4–6 months before the period ends), čl. 122 st. 1–2 (90 + 30 days from the end of applications) vs čl.
    160 st. 1 tač. f (6 months from the announcement) → C16; čl. 123 st. 2 (≥ 3); čl. 124 st. 1, 3 and čl. 126 tač. b–f (30,
    7; 5, 5, 15, 30, 5 days).
  - čl. 116 st. 5 (≥ 5-year cycles), čl. 149 st. 2–3 (4 years; students 1 year), čl. 153 st. 2–3, čl. 17 st. 2 (2 years),
    čl. 172a st. 2 (1 year), čl. 23 st. 1, čl. 24 st. 1 (5 years).
  - čl. 160 (fines 1,000–5,000 KM; 100–500 KM); remedies of 30 days (čl. 41 st. 4, 42 st. 5, 47 st. 3, 48 st. 4, 50 st. 8, 59
    st. 5, 61 st. 3, 63 st. 13, 65 st. 6, 70 st. 6, 74 st. 7, 125 st. 4, 157 st. 5), čl. 50 st. 5, 7 (60 / 30 days), čl. 83
    st. 3 (30 days).

## 6. Mechanical, not recorded

- čl. 47 st. 4 'Registar iz stava (2)' (st. 1).
- čl. 48 st. 1: title of the new rulebook (čl. 41 st. 5) with the gazette number 36/14 of the old one, repealed by čl. 179
  st. 1 tač. d; čl. 79 st. 3 names two rulebooks with the titles of those repealed by čl. 179 st. 1 tač. d–e ('koje donosi
  ministar', read as the new ones).
- čl. 32 st. 6 'člana 31. st. (3) i (4)' after 28/25 renumbered the exemptions (st. 5 is full disability).
- čl. 72 st. 6 'Izuzetno od stava (4)' (st. 5).
- čl. 130 st. 3 'Pravilnikom iz člana 112. stav (4)' (čl. 112 st. 4 speaks of the statute and a general act).
- čl. 160 st. 1 tač. e '(član 79. ovog zakona)' and tač. h '(čl. 132. i 134. ovog zakona)': articles without the rule cited.
- čl. 39 tač. b 'Strategiju razvoja visokog obrazovanja Kantona Sarajevo' (the institution's own strategy, čl. 23, meant).
- čl. 157 st. 3–4 'Registar akreditovanih visokoškolskih ustanova' against čl. 47 'Registar visokoškolskih ustanova'.
- čl. 127 st. 2 tač. c: missing conjunction ('jedan dodatna naučna rada … dva dodatna mentorstva').
- čl. 170: heading names faculties, schools and academies, text only 'Teološki fakulteti … zadržava'.
- Student bodies named three ways (čl. 63 st. 8, 68 st. 4, 72 st. 7).
- Stale gazette lists: čl. 26 st. 5, 27 st. 2, 139 st. 1 (ZOR 26/16, 89/18), 83 st. 5.
- Slips as printed (meta): čl. 89 st. 3 'traje traje' (LINT-00116), čl. 127 st. 2 'listi listi', čl. 63 st. 3 'radnog
  Odnosa', čl. 66 st. 2 'visoškolske', čl. 68 st. 7 and 21 st. 5, 22 st. 2, 58 st. 12, 60 st. 7 'odražvat', čl. 72 st. 2
  'javog', čl. 87 'nastave baze', čl. 93 st. 2 'regulsanih', st. 3 'kvalifakacije', st. 10 'zbrini registar', čl. 94 st. 2
  'redovni student', čl. 10/39 tač. g, 55, 108 'uzmnemiravanja', 'seksulanog', čl. 16 st. 1 'cjelokupnominovacionom', čl.
  28 st. 2, 161 st. 2 'umjetničkoistrživačkog', čl. 34 st. 1 'isklljučivo', čl. 108 st. 3 tač. f 'spiola', čl. 111 st. 3 'u
  f)', čl. 134 st. 5 'visokoškoslke', čl. 163 st. 5 'orginizacione', čl. 167 st. 1 'ze tekuću godinu'.

## 7. Coverage

All 181 entries of KS read in full (čl. 1–180, 172a), all 66 articles of FW, the state accreditation decision and the
state register rulebook in full, ZOR čl. 1, 56, 73, 74, 94, and the KS school act where it meets higher education. Not
available in corpus and not used: the acts listed in section 1 (state data-protection law, KS research and student
organisation laws, RBiH Zakon o ustanovama, FBiH budget and treasury laws, KS rulebook 50/16, the replaced 33/17 law and
its bylaws), the 2022 wording of čl. 31, the Agency's accreditation rules and the criminal procedure codes (C10 doubt).
Ambiguities are stated in the candidates' doubts (C2 private universities and art professors, C9 the definition, C10
court orders and deans, C12 a minimum procedure, C13 suspension against extension, C14 'napredovanje', C15 foreign
accreditation and implied eligibility, C16 the application period, C17 the composite Government act, C18 the composite
dismissal) and in section 3 (čl. 124 / 126 tač. e, čl. 157).

Quote check: every quoted norm above was checked with `scripts/show.py article` by `$TMPDIR/mh221/check_quotes.py`
(section 2 quotes, ' … ' pieces in order, whitespace and quote marks normalised): 90 quoted norms, all passed; the 14
norm lines without a quote only point back to a norm quoted earlier ('as C1', 'as C4').

## Parent session's decisions (MH-221)

The parent session reread every proposed candidate against `show.py article` for the KS act and the framework law,
and `scripts/check_findings.py` checked every quote verbatim.

- Recorded as candidates (`found_in` MH-221, jurisdiction `canton:Sarajevo`): C1 → BIH-0830, C2 → BIH-0831,
  C3 → BIH-0832, C4 → BIH-0833, C5 → BIH-0834, C6 → BIH-0835, C7 → BIH-0836, C8 split as for RS (BIH-0328/0329):
  second cycle → BIH-0837, third cycle and semester → BIH-0838; C9 → BIH-0839, C10 → BIH-0840, C11 → BIH-0841,
  C12 → BIH-0842, C13 → BIH-0843, C15 → BIH-0844 (impossible_duty), C16 → BIH-0845, C18 → BIH-0846.
- Dropped: C14 ('napredovanje u višeg lektora'): 'napredovanje' reads naturally as an advancement within the lector's
  post (pay grade or work place under the institution's acts), not the award of a new academic title; the title list of
  čl. 111 st. 2 is untouched. Kept as a mechanical oddity. C17 (tuition, čl. 31 st. 1 / čl. 106 st. 6): the
  Government's determination of the competition's tuition and its prior consent to the board's decision are read as one
  act, so the board proposes and the Government approves; both provisions are honoured and no situation is governed two
  ways.
- čl. 97 st. 8 (51–100 students): searched with the discovery schedule `ks-vo-97` (fresh Lean search): no overlap, a
  gap from 51 to 100 students; reread: the clause 'a najkasnije do 4 dana prije novog termina za polaganje ispita' gives
  every exam an outcome, so the band is no gap in the defect sense (not recorded).
