# MH-176: Zeničko-dobojski kanton, Zakon o visokom obrazovanju: what was compared, proposed, dropped and left

## 1. Read in full

- `corpus/canton-zenicko-dobojski/zakon-o-visokom-obrazovanju/` (ZDK): Zakon o visokom obrazovanju, Službene novine
  Zeničko-dobojskog kantona 12/22, 15/24 – autentično tumačenje, 5/25, 12/26, 19/26 (meta.json; no consolidated text,
  the amending laws applied by `scripts/corpus/amend.py`). All 160 entries read with `show.py articles`: čl. 1–159 and
  62a (čl. 63 repealed by 12/26 čl. 4, kept empty). Scope, definitions and transitional/final articles first (čl. 1–4,
  12, 145–159), then the rest in order. meta.json notes and the edit list
  `scripts/corpus/amendments/canton-zenicko-dobojski-zakon-o-visokom-obrazovanju.json` read for what each amending law
  wrote: 5/25 čl. 2 tač. a and m, 49 st. 4, 52 st. 4–8, 53 st. 4, 54 tač. b, f, m (then), 56 st. 2 tač. d, m, p, 58 st. 3–4,
  60 st. 2, 62 (st. 1 tač. e, st. 2, st. 3–5 then, st. 6 and 9 then), 80 (whole article), 92 (heading), 119 st. 4–6,
  121 st. 5; 12/26 čl. 54 tač. m (now), deletion of 62 st. 3–4 (5/25's), renumbering, new čl. 62a, repeal of čl. 63,
  deletion of čl. 147 st. 1 tač. c; 19/26 deletion of čl. 60 st. 4 (vice-rector in the senate without a vote). The
  amending laws' own transitional and final articles are not applied and not in corpus (only the meta note that each
  enters into force on the eighth day after publication); the text of the 15/24 authentic interpretation is not in corpus,
  only the meta note (čl. 54 tač. b and čl. 56 st. 2 tač. d: the pravilnik o radu is adopted by the governing board).
- `corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` (FW): Okvirni zakon o visokom obrazovanju u
  Bosni i Hercegovini, Službeni glasnik BiH 59/07, 59/09, all 66 articles.
- `corpus/state/odluka-o-kriterijima-za-akreditaciju-visokoskolskih-ustanova-u-bosni-i-hercegovini/` (Odluka, Službeni
  glasnik BiH 96/16): preamble, čl. 1–3 and the ten criteria. Qualitative criteria only (no staffing share, no periods);
  nothing in ZDK collides with them.
- `corpus/fbih/zakon-o-radu/` (ZOR, Službene novine FBiH 26/16, 89/18, 23/20, 44/22, 39/24), cited by ZDK čl. 94 st. 2:
  čl. 1, 20a, 94 (and the search for special-law clauses).
- Compared: ZDK within itself, and against FW article by article: institutions and university definition (čl. 14 / FW
  čl. 10), bodies (čl. 49–62a / FW čl. 13–18), board (čl. 52–54 / FW čl. 14–15), senate (čl. 55–56 / FW čl. 16), rector
  (čl. 57–62a / FW čl. 17–18), titles, periods, conditions, competition (čl. 77–87 / FW čl. 27–34), employment (čl. 88–94
  / FW čl. 33 st. 4, 35), students (čl. 95–113 / FW čl. 36–41), cycles, ECTS, titles (čl. 118–119 / FW čl. 5–6),
  accreditation and licence (čl. 30–35 / FW čl. 48–49), transitional (čl. 152–158 / FW čl. 56–64).
- Binding force: FW čl. 63 st. 1 ('Zakoni Republike Srpske i kantonalni zakoni iz oblasti visokog obrazovanja uskladit će
  se s odredbama ovog zakona …'), st. 2 leaves to the cantons 'Sva pitanja … koja nisu regulirana ovim zakonom'. Unlike TK,
  ZDK names the framework: čl. 12 defines it ('Okvirnim zakonom o visokom obrazovanju u Bosni i Hercegovini („Službeni
  glasnik Bosne i Hercegovine“, broj: 59/07 i 59/09, u daljem tekstu: Okvirni zakon)'), čl. 119 st. 1 and čl. 120 st. 2
  apply it, and čl. 155 applies it subsidiarily ('Na pitanja koja nisu bliže uređena ovim zakonom, adekvatno se primjenjuje
  Okvirni zakon'), as USK 26/24 čl. 1 st. 2 did in BIH-0280. No ZDK clause says the framework prevails. Every
  entity_vs_state candidate carries the open question MH-149 recorded (whether the State could bind cantonal education
  law; BiH Constitution čl. III), as BIH-0326, BIH-0328, BIH-0668 do.

## 2. Proposed candidates (8)

Quotes verified with `python3 scripts/show.py article <dir> "<citation>"` (substring, whitespace aside), all OK.
ZDK = Zakon o visokom obrazovanju, Službene novine Zeničko-dobojskog kantona 12/22, 15/24 – autentično tumačenje, 5/25,
12/26, 19/26. FW = Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini, Službeni glasnik BiH 59/07, 59/09.

### C1. Re-election of a rector or college director: elected for four years 'and may be re-elected' (FW čl. 18 st. 5) vs at most two consecutive mandates in the same institution (ZDK čl. 58 st. 2)

- kind `permission_conflict`, scope `entity_vs_state`, severity low (as BIH-0326: one election every four years per
  public institution), subject to the binding doubt.
- Norms:
  1. FW čl. 18 st. 5: "Rektor, odnosno direktor bira se na mandat od četiri godine i može biti ponovo izabran."
  2. ZDK čl. 58 st. 2: "Ista osoba se može imenovati na dva uzastopna mandata u istoj visokoškolskoj ustanovi."
  3. ZDK čl. 58 st. 1 (context, the same words as FW): "Rektora javnog univerziteta i direktora javne visoke škole bira i konačno imenuje senat na osnovu javnog konkursa na mandat od četiri godine, i može biti ponovo izabran."
  4. ZDK čl. 157 st. 2 (counting): "Tekući mandati organa rukovođenja iz stava (1) ovog člana, računaju se kao prvi mandat"
  5. FW čl. 63 st. 1: "Zakoni Republike Srpske i kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama ovog zakona u periodu od šest mjeseci nakon njegovog stupanja na snagu."
- Addressee: the senate electing the rector of a public university or the director of a public college (ZDK čl. 56 st. 2
  tač. f, čl. 58 st. 1; FW čl. 18 st. 1, 3).
- Witness: a full professor elected rector of a public university in the canton for 2023–2027 and re-elected for
  2027–2031 (both under 12/22) applies in 2031 for a third consecutive mandate and meets čl. 57 st. 2. ZDK čl. 58 st. 2
  limits one person to two consecutive mandates, so the senate may not elect him; FW čl. 18 st. 5 makes him re-electable
  with no number. Control: the first re-election (second mandate) is allowed by both.
- Reading: as BIH-0326 (certified, RS 'sa mogućnošću još jednog izbora'): FW 'može biti ponovo izabran' grants
  re-election without a number (FW counts where it means to, čl. 33 st. 1); ZDK 'može se imenovati na dva uzastopna
  mandata' permits two and so excludes a third consecutive one. Within ZDK, st. 2 is the special rule to st. 1's 'i može
  biti ponovo izabran' (no intra-act pair).
- Priority: different legal orders, so neither specialis nor posterior; no clause of either defers to the other (ZDK čl.
  155 applies FW only to questions ZDK does not regulate more closely).
- Doubts: (1) the bar is on consecutive mandates only (a rector may return after a break), narrower than RS; it still
  forbids what FW permits in the witness. (2) The other reading of BIH-0326 (FW leaves the number to the institution's
  right to 'izabrati svoja upravna i rukovodna tijela i odrediti im mandat', FW čl. 22). (3) Binding force. Not claimed:
  ZDK čl. 62 st. 7 (5/25: 'Lice koje je razriješeno prije isteka mandata ne može ponovo obavljati istu funkciju') bars a
  rector dismissed early from any later election; that is an eligibility condition of the kind the parent did not record
  for TK (C8 of mh-167, the pension bar), not a limit on the number of re-elections.

### C2. Term of the governing board members the senate appoints: four years (FW čl. 15 st. 2) vs tied to the term of the founder's members, and a replacement only for the rest of the current board's term (ZDK čl. 52 st. 5, čl. 53 st. 4, both written by 5/25)

- kind `duty_conflict`, scope `entity_vs_state`, severity low (as BIH-0322), subject to the binding doubt.
- Norms:
  1. FW čl. 15 st. 2: "Senat univerziteta imenuje i razrješava članove upravnog odbora na mandat od četiri godine, u javnoj i transparentnoj proceduri javnog konkursa."
  2. ZDK čl. 52 st. 5: "Mandat članova upravnog odbora koje imenuje osnivač je četiri godine, a mandat članova upravnog odbora koje imenuje senat je vezan za mandat članova upravnog odbora koje imenuje osnivač."
  3. ZDK čl. 53 st. 4: "Mandat člana upravnog odbora koji je imenovan na mjesto razriješenog člana upravnog odbora iz stavova (2) i (3) ovog člana, traje do isteka mandata aktuelnog upravnog odbora."
  4. ZDK čl. 52 st. 3 (who appoints): "a dva predstavnika iz reda stalno uposlenih i jednog predstavnika iz reda studenata imenuje senat visokoškolske ustanove u javnoj i transparentnoj proceduri javnog konkursa u skladu sa statutom."
  5. FW čl. 63 st. 1 (as C1).
- Addressee: the senate of a public university appointing its three board members (one act fixing the term).
- Witnesses: (a) the Government appoints the founder's four members on 1 March 2026; the senate's public competition
  ends and it appoints its three members on 1 June 2026. ZDK čl. 52 st. 5 ties their term to the founder's members' (to 28
  February 2030, three years and nine months); FW čl. 15 st. 2 requires the senate to appoint 'na mandat od četiri
  godine'. (b) A staff member appointed by the senate is dismissed under the statute (ZDK čl. 53 st. 3) two years into the
  board's term; the senate appoints a replacement, whose term ZDK čl. 53 st. 4 ends with the current board's (two years);
  FW: four years. A term is one length; no appointment honours both.
- Temporal: both ZDK provisions are 5/25's (it replaced the 12/22 čl. 52 st. 4 'Mandat članova upravnog odbora je četiri
  godine', edit list 'expect'); from 5/25's entry into force (day not in meta).
- Priority: different orders; no clause. Within ZDK no pair (st. 5 is the whole rule).
- Doubts: (1) a replacement for the rest of a term (witness b) is a common device FW does not mention; FW may be read as
  fixing the board's term, not each appointment's. Witness (a) does not rest on replacement. BIH-0322 (certified) took FW
  st. 2 as fixing every senate appointment at four years (RS one-year student member). (2) ZDK čl. 107 st. 3 also ends a
  student member's membership when the student status ends ('bez obzira na mandat'); not claimed (an end by loss of
  status is closer to a dismissal FW st. 2 allows). (3) Binding force. Control: founder members (four years, FW st. 1 does
  not fix their term; BIH-0365 rejected reading st. 2 as covering them).

### C3. Re-election of a docent or associate professor: 'with the possibility of re-election', unlimited (FW čl. 33 st. 1) vs a staff member who does not meet the conditions for promotion 'ima pravo na jedan reizbor' in the same title (ZDK čl. 79 st. 5)

- kind `permission_conflict`, scope `entity_vs_state`, severity medium (as BIH-0325: every docent and associate
  professor who is not promoted after a re-election), subject to the binding doubt and a reading doubt.
- Norms:
  1. FW čl. 33 st. 1: "docent na period od pet godina s mogućnošću ponovnog izbora;" and "vanredni profesor na period od šest godina s mogućnošću ponovnog izbora;"
  2. ZDK čl. 79 st. 5: "akademsko osoblje visokoškolske ustanove koje ne zadovolji uslove za napredovanje u više zvanje (docent, vanredni profesor i redovni profesor) ima pravo na jedan reizbor u isto nastavničko odnosno saradničko zvanje (viši asistent isključivo ako postigne stepen trećeg ciklusa)."
  3. ZDK čl. 78 st. 1 tač. d (the general period, FW's words): "docent na period od pet godina s mogućnošću ponovnog izbora;"
  4. ZDK čl. 79 st. 6 (what follows a failed election): "Sa nastavnikom i saradnikom koji nakon isteka izbornog perioda ne bude izabran u isto ili više zvanje, visokoškolska ustanova može, prije otkazivanja ugovora o radu, ponuditi članu akademskog osoblja zaključivanje novog ugovora o radu na poslovima za koje se ne traži izbor u akademsko zvanje"
  5. FW čl. 63 st. 1 (as C1).
- Addressee: the senate electing academic staff (ZDK čl. 56 st. 2 tač. h; FW čl. 16 st. 2); ZDK čl. 148 st. 1 tač. d–e
  fines elections contrary to čl. 79–80, 83–87.
- Witness: a docent elected in 2016 and re-elected in 2021, who in 2026 still does not meet the conditions for associate
  professor (ZDK čl. 83 tač. b), applies in the competition for election 'u isto zvanje' (čl. 79 st. 5 first clause). ZDK
  gives a right to one re-election, which he has used, and čl. 79 st. 6 leads to the end of his contract; FW čl. 33 st. 1
  lets him be re-elected again. Same shape for an associate professor (vanredni → redovni) and a senior assistant with a
  doctorate. Control: a first re-election is allowed by both.
- Reading: as BIH-0325 / BIH-0334 (certified: RS 'jedan reizbor', Brčko 'jednog ponovnog izbora'), FW's 'mogućnošću
  ponovnog izbora' unlimited. ZDK 'pravo na jedan reizbor' read as a cap: it stands against the uncounted 'mogućnošću
  ponovnog izbora' of čl. 78 st. 1 tač. d–e in the next article, and čl. 79 st. 6 deals with staff not re-elected 'prije
  otkazivanja ugovora o radu'. Within ZDK st. 5 is the special rule to čl. 78 (no intra-act pair).
- Doubts: (1) 'ima pravo na jedan reizbor' could be read as a guaranteed minimum (a right to one, further re-elections
  neither granted nor barred); then no collision. Brčko had an express consequence (no new contract, čl. 135); ZDK has only
  čl. 79 st. 6's permission to offer other work. (2) The parenthesis '(docent, vanredni profesor i redovni profesor)' names
  the higher titles one fails to reach; read so. (3) Binding force.

### C4. Full professor: 'uspješno mentorstvo' of second- and third-cycle candidates as a minimum condition (FW čl. 28) vs 'uspješno mentorstvo ili komentorstvo' (ZDK čl. 83 tač. a)

- kind `permission_conflict`, scope `entity_vs_state`, severity low; the reading doubt is real.
- Norms:
  1. FW čl. 28: "redovni profesor: proveden najmanje jedan izborni period u zvanju vanrednog profesora, najmanje dvije objavljene knjige, najmanje osam naučnih radova objavljenih u priznatim publikacijama, sve nakon sticanja zvanja vanrednog profesora, te uspješno mentorstvo kandidata za stepen drugog i trećeg ciklusa."
  2. ZDK čl. 83 tač. a: "redovni profesor: proveden najmanje jedan izborni period u zvanju vanrednog profesora, najmanje dvije objavljene knjige, najmanje osam naučnih radova objavljenih u priznatim publikacijama, sve nakon sticanja zvanja vanrednog profesora, te uspješno mentorstvo ili komentorstvo kandidata za stepen drugog i trećeg ciklusa;"
  3. ZDK čl. 83 tač. b (the act's own contrast: mentorship alone for associate professor): "te mentorstvo kandidata za stepen drugog ciklusa;"
  4. FW čl. 63 st. 1 (as C1).
- Addressee: the senate electing (ZDK čl. 56 st. 2 tač. h; čl. 148 st. 1 tač. e fines an election contrary to čl. 83).
- Witness: an associate professor with one full period, two books and eight papers since his election, who has been
  co-mentor (not mentor) of one master's and one doctoral candidate who defended. ZDK tač. a lets the senate elect him full
  professor; FW čl. 28 requires successful mentorship of second- and third-cycle candidates.
- Shape: BIH-0327 (certified, RS: defence-committee membership as an alternative to mentoring) and the weaker limb of
  BIH-0665 (TK 'mentorstvo/komentorstvo'). Here it is the only departure, and ZDK itself treats co-mentorship as something
  other than mentorship ('mentorstvo ili komentorstvo' in tač. a against 'mentorstvo' alone in tač. b).
- Doubts: (1) FW does not define 'mentorstvo'; a co-mentor shares the mentoring, and a certify session may hold a
  co-mentorship to be a mentorship in FW's sense (then no collision). (2) Binding force.

### C5. Assistant and senior assistant kept in the title beyond the election period during a declared natural disaster, epidemic, pandemic or war: up to 36 more months (ZDK čl. 92 st. 2) vs assistant four years without re-election, senior assistant re-elected only with a third-cycle degree, the contract only for the period of election (FW čl. 33 st. 1, 4)

- kind `permission_conflict` ('mogu produžiti'), scope `entity_vs_state`, severity low (only while such a state is
  declared; as BIH-0280's doubt).
- Norms:
  1. ZDK čl. 92 st. 2: "Izuzetno, za vrijeme trajanja proglašenja stanja prirodne nesreće ili stanja epidemije ili pandemije ili ratnog stanja, asistent i viši asistent mogu produžiti izborni period, a najduže 36 mjeseci od dana isteka izbornog perioda, o čemu konačnu odluku donosi senat"
  2. ZDK čl. 78 st. 1 tač. a (the general rule, FW's words): "asistent na period od četiri godine bez mogućnosti reizbora;"
  3. ZDK čl. 80 st. 2 (the extension exists in the act): "član akademskog osoblja u saradničkom zvanju kojem je produžen izborni period"
  4. FW čl. 33 st. 1: "asistent na period od četiri godine bez mogućnosti reizbora; - viši asistent na period od pet godina s mogućnošću ponovnog izbora isključivo ako postigne stepen trećeg ciklusa;"
  5. FW čl. 33 st. 4: "Akademsko osoblje zaključuje ugovor o radu s visokoškolskom ustanovom na određeno vrijeme, i to na period na koji je izabran."
  6. FW čl. 63 st. 1 (as C1).
- Addressee: the senate deciding finally on the extension (ZDK čl. 92 st. 2).
- Witness: an assistant elected for four years whose period ends while a state of natural disaster is declared in the
  canton; the senate extends his period by 36 months, so he serves seven years as assistant. ZDK allows it; FW fixes four
  years without re-election and ties the contract to the period of election. Likewise a senior assistant without a
  doctorate kept eight years.
- Shape: BIH-0280 (certified, USK extension by two or three years) and BIH-0664 (TK). Within ZDK, čl. 92 st. 2 is an
  express exception ('Izuzetno') to čl. 78 (no intra-act pair).
- Doubts: (1) as BIH-0280: an extension of the period is not in form a re-election; the bar is drawn from FW st. 1 and st.
  4 together. (2) Narrow: only during a declared state (a reader may argue force majeure). (3) Binding force. Not claimed:
  čl. 92 st. 1 (periods 'za izbor u naučna zvanja miruju' during leave, sick leave over three months, public office): its
  words reach scientific titles, and a pause for maternity leave is a protection FW does not address.

### C6. The term 'univerzitet' limited to institutions with at least five programmes in at least three listed scientific areas (FW čl. 10 st. 2) vs a university in the field of arts may be founded with all three levels of study in at least three areas of art (ZDK čl. 14 st. 3)

- kind `permission_conflict`, scope `entity_vs_state`, severity low (no arts university is known in the canton).
- Norms:
  1. FW čl. 10 st. 2: "odnosi se na visokoškolsku ustanovu koja realizira najmanje pet različitih studijskih programa iz najmanje tri naučne oblasti – prirodne nauke, tehničke nauke, biomedicina i zdravstvo, biotehničke nauke, društvene nauke i humanističke nauke."
  2. ZDK čl. 14 st. 3: "Izuzetno od stava (1) ovog člana univerzitet u polju umjetnosti može se osnovati ako ima sva tri nivoa studija iz najmanje tri oblasti umjetnosti."
  3. ZDK čl. 14 st. 2 (the general rule, FW's words): "koja realizira najmanje pet različitih studijskih programa iz najmanje tri naučne oblasti – prirodne nauke, tehničke nauke, društvene nauke, biomedicina i zdravstvo, biotehničke i humanističke nauke."
  4. FW čl. 63 st. 1 (as C1).
- Addressees: the founder (ZDK čl. 18 st. 4, čl. 21; the Assembly for a public one) and the Ministry, whose licence fixes
  'vrsta ustanove' (čl. 30 st. 2).
- Witness: a founder sets up a 'univerzitet' with first, second and third cycles in music, fine arts and drama only. ZDK
  st. 3 allows it; FW čl. 10 st. 2 limits the term to institutions with five programmes in three of the six listed areas,
  and the arts are none of them (ZDK itself sets 'oblasti umjetnosti' apart from 'naučne oblasti').
- Shape: BIH-0668 (TK). Within ZDK st. 3 is an express exception (its 'od stava (1)' should read 'od stava (2)': section
  6). Doubts: as BIH-0668 ('ograničen je … odnosi se na' read as a restriction on what may be founded and licensed);
  binding force.

### C7. Senate of a public college: at least 15 % students 'predstavnici sva tri studijska ciklusa' (ZDK čl. 55 st. 3), where a college is accredited for the first cycle and its students are all first-cycle students (čl. 14 st. 4, čl. 109 st. 3)

- kind `impossible_duty`, scope `intra_act`, severity low (public colleges only; the literal reading).
- Norms:
  1. ZDK čl. 55 st. 3 (duty_norm): "Najmanje 15% članova senata su studenti, predstavnici sva tri studijska ciklusa, koje bira studentski predstavnički organ."
  2. ZDK čl. 49 st. 2 (a college has a senate): "Organi visoke škole su: … b) senat i"
  3. ZDK čl. 14 st. 4: "Visoka škola je visokoškolska ustanova koja je akreditovana za davanje diploma i stepena prvog ciklusa"
  4. ZDK čl. 109 st. 3: "Studentski predstavnički organ visoke škole čine predstavnici studenata iz svih studijskih programa i svih studijskih godina."
  5. ZDK čl. 50 (private institutions excluded from the witness): "Nadležnost, broj, sastav, trajanje mandata, način izbora i razrješenja kao i način rada i odlučivanja organa privatne visokoškolske ustanove, uređuje se statutom"
- Situation: a public college (ZDK čl. 57 st. 3, čl. 58 st. 1 'javne visoke škole') constitutes its senate. čl. 55 st. 3
  requires at least 15 % student members who represent all three cycles, elected by the student representative body; the
  college gives first-cycle degrees only (čl. 14 st. 4; FW čl. 10 st. 3 'ograničen je na … prvog ciklusa'), so it has no
  second- or third-cycle students, and its student body consists of its own students (čl. 109 st. 3). No composition of
  its senate meets 'predstavnici sva tri studijska ciklusa'.
- Why not the other acts' wording: FW čl. 16 st. 4, TK, ZP and Brčko say 'iz svakog ciklusa' (ambiguous: each cycle the
  institution has); USK čl. 80 st. 2 says 'sa svih ciklusa studija koji se organiziraju na visokoškolskoj ustanovi'. ZDK
  alone says 'sva tri'.
- Doubts: (1) the intended reading is surely 'of the cycles the institution has'; the finding rests on the words. (2)
  Whether a college may be accredited for a second cycle: čl. 14 st. 4 does not say 'only', but FW čl. 10 st. 3 limits
  the term so, and no college could ever run a third cycle (čl. 14 st. 2 gives all three to universities); the third cycle
  alone makes the duty impossible. (3) Whether a public college exists in the canton (scope non-empty in law).

### C8. Experts who evaluate an institution or programme for accreditation: appointed by the Agency on the education authorities' proposal (FW čl. 49) vs appointed by the Ministry from the Agency's list (ZDK čl. 32 st. 3)

- kind `duty_conflict`, scope `entity_vs_state`, severity medium (every accreditation and re-accreditation procedure in
  the canton; ZDK čl. 33 st. 3 limits accreditation to five years), subject to the binding doubt.
- Norms:
  1. FW čl. 49: "U oblasti akreditacije, Agencija je nadležna za: … imenovanje komisije stručnjaka, na osnovu prijedloga nadležnih obrazovnih vlasti u pogledu izbora stručnjaka s utvrđene liste stručnjaka;"
  2. FW čl. 49 (the term): "raspisivanje javnog konkursa za izbor domaćih i međunarodnih stručnjaka za ocjenjivanje i reviziju kvaliteta i davanje preporuka o akreditaciji visokoškolskih ustanova, odnosno njihovih studijskih programa (u daljnjem tekstu: stručnjaci);"
  3. ZDK čl. 32 st. 3: "Stručnjake za ocjenu i reviziju kvaliteta određene visokoškolske ustanove, odnosno studijskog programa imenuje ministarstvo sa liste eksperata koju vodi Agencija."
  4. FW čl. 63 st. 1 (as C1).
- Addressees: the cantonal Ministry and the Agency, for the one act appointing the experts of a given procedure.
- Witness: in 2026 the public university applies to the Ministry for re-accreditation (ZDK čl. 33 st. 1, 3). ZDK čl. 32 st.
  3 requires the Ministry to appoint the experts 'za ocjenu i reviziju kvaliteta' of that university from the Agency's
  list; FW čl. 49 gives the appointment of the commission of experts ('stručnjaci … za ocjenjivanje i reviziju kvaliteta')
  to the Agency, the authorities only proposing. If the Ministry appoints, it makes the act FW gives the Agency; if the
  Agency appoints, the Ministry has not done what ZDK requires.
- Control: Brčko follows FW (čl. 14 tač. n: the Odjeljenje 'predlaže Agenciji stručnjake s utvrđene liste stručnjaka u
  skladu s članom 49 alineje 4 Okvirnog zakona'), so the departure is ZDK's.
- Shape: BIH-0332 (certified, RS: doctoral commissions appointed by the council instead of the senate). Priority:
  different orders; no clause.
- Doubts: (1) 'imenuje' in ZDK could be read as the Ministry's choice that becomes its proposal to the Agency (then both
  honoured); the words are an appointment. (2) Binding force; FW čl. 49 is a competence of a State body, which is the
  strongest ground for the framework here.

## 3. Earlier leads, each dispositioned (`mh-175-zdk-education.md`, "Zakon o visokom obrazovanju (12/22, 15/24, 5/25, 12/26, 19/26)")

| Lead | Disposition | Reason |
|---|---|---|
| čl. 62 st. 2 (senate dismisses on its grounds) and st. 4 (proposals to the senate) vs čl. 62a st. 7 (12/26: board may dismiss early 'samo' for grave breaches or ignored measures); čl. 54 tač. m (12/26) vs čl. 56 st. 2 tač. f | dropped | Two competences, not a collision: the senate dismisses on čl. 62 st. 2 tač. a–e on a proposal of čl. 62 st. 4; the board dismisses only in čl. 62a's cases ('u slučajevima i po postupku propisanim ovim Zakonom', čl. 54 tač. m). Where a financial irregularity is also 'izvršava [zadatke] protivno njima' (čl. 62 st. 2 tač. a), čl. 62a is both the special rule (financial irregularities, graded, with its own procedure, st. 2–12) and the later one (12/26), and 12/26 deleted 5/25's st. 3–4 that routed financial grounds through the senate: specialis and posterior point the same way, settled for čl. 62a. 'samo' in st. 7 limits the board, not the senate. Neither norm requires what the other forbids. FW regulates no dismissal of the rector (čl. 16 st. 2 'bira', čl. 18), and čl. 17 st. 2 has the rector answer to the board for business: no entity_vs_state pair (FW čl. 63 st. 2). čl. 149 st. 1 tač. a fines dismissals contrary to čl. 58 and 62, not 62a: silence on a sanction. |
| čl. 62 st. 6: 'Postupak razrješenja prorektora i uređuje se statutom' (5/25 čl. 9 st. 7 as written); nothing sends the rector's or director's dismissal procedure to the statute | mechanical (stray 'i'); no gap | The outcome is given (the senate decides, čl. 62 st. 2; proposers st. 4; acting rector st. 3; the board's procedure čl. 62a st. 8–12); how the senate deliberates is its way of work, left to the statute (čl. 55 st. 2, čl. 48 tač. t). čl. 58 st. 4 (5/25) likewise dropped dismissal from the statute's matters. |
| čl. 62 st. 5: vice-rector dismissal on grounds 'iz st. (1) i (2)'; st. 1 lists how a term ends | mechanical | st. 1 tač. a–e are not dismissal grounds (st. 1 tač. e, conviction, now ends the term by itself, 5/25); read 'st. (2)'. |
| čl. 62a st. 4: measures for minor irregularities, no body imposing them | dropped | čl. 54 tač. m gives the board 'izriče mjere'; čl. 62a st. 8 'upravni odbor je dužan utvrditi prirodu, težinu i posljedice'. |
| čl. 147 st. 1 tač. c deleted with čl. 63 (12/26); čl. 149 st. 1 tač. a fines breaches of čl. 58 and 62, not 62a | dropped | The duty to suspend unlawful acts (čl. 63) was repealed, so its offence went with it: consistent, no dead reference left (search for 'člana 63' finds none). No fine for a dismissal contrary to čl. 62a is silence on a sanction, not a conflict and not a gap in an express domain. |
| čl. 92: heading 'akademska zvanja' (5/25), st. 1 still 'naučna zvanja'; čl. 2 tač. a (5/25) vs čl. 9 tač. g and čl. 48 tač. f (scientific, research titles) | mechanical; no definition_defect | One definition of 'akademsko osoblje' (čl. 2 tač. a, FW čl. 27 st. 1's three kinds); scientific and research titles (čl. 9 tač. g, 48 tač. f, 72 st. 3–4, 74 st. 3) are titles of the research law (FW čl. 21 st. 2: 'Posebnim zakonom reguliraju se pitanja naučnoistraživačkog rada'), outside 'akademsko osoblje'. Nothing is unsatisfiable or indeterminate; 5/25 left the older words. čl. 92 st. 1 is not dead (a teacher may hold a scientific title, čl. 74 st. 3), but its heading shows the meaning. FW čl. 6 st. 4 concerns titles from cycles, not research titles. |
| čl. 56 st. 2 tač. p (5/25: the senate only proposes the enrolment policy; no body adopts it) and čl. 142 st. 3 (the senate sets quotas) | dropped | No conduct required and forbidden; quotas (čl. 142 st. 3) and the selection procedure and criteria (čl. 99 st. 2, the institution) are given; who adopts the policy is left to the statute (čl. 48 tač. u, čl. 54 tač. n 'druge poslove u skladu sa zakonom, aktom o osnivanju i statutom'): not a gap. |
| čl. 14 st. 3 ('Izuzetno od stava (1)'), čl. 30 st. 3 ('Kriterije iz stava (1)'), čl. 129 st. 4 ('mimo rokova utvrđenih u stavu (2)'), čl. 28 st. 5 ('tački a), b) i e)' without the paragraph) | mechanical | Section 6. čl. 14 st. 3 is also the norm of C6. |
| čl. 2 tač. n (standards and norms adopted by the Government) vs čl. 23 st. 1 (criteria and standards for founding adopted by the Ministry); čl. 151 | dropped | Two instruments: 'standardi i normativi za obavljanje djelatnosti' (Government, čl. 2 tač. n, čl. 151, used in čl. 38 st. 2, 67 st. 1, 146 st. 3) and 'kriterije i standarde za osnivanje' (Ministry, čl. 23 st. 1), matching FW čl. 48's 'preporuka o kriterijima i standardima … kantonalnim ministarstvima … za osnivanje'. An institution must meet both, which is possible; neither body is made exclusive for the other's document. Not one term defined twice (definition_defect needs one term in one scope). |
| čl. 26 st. 2 (at least one year to remedy deficiencies) vs čl. 35 st. 2 (at most six months) | dropped (flag for the parent) | Same measure, disjoint intervals (≥ 12 vs ≤ 6 months), but different procedures on a full reading: čl. 26 (heading 'Periodično utvrđivanje uslova za rad') is the Ministry's own check at least once in five years (st. 1), st. 2 its consequence; čl. 35 st. 1 starts from 'Ako se na temelju inspekcijskog nadzora utvrdi' and concerns the conditions 'iz licence i akreditacije'; the inspection itself sets a 'primjeren rok' under čl. 146 st. 3 and 7. This is the TK wording before 16/22 ('Ako se na osnovu inspekcijskog …'), of which mh-167 (C5, BIH-0666) said the overlap with the periodic check was 16/22's. Overlap only if the Ministry's periodic finding were itself made on an inspection; the act does not say the Ministry checks by inspection (its own supervision is čl. 145, the inspection is another body, čl. 146). Both provisions are 12/22's, so no posterior. Would become a candidate if the parent reads čl. 26 st. 2's 'Ako Ministarstvo utvrdi' as any Ministry finding, including one acting on an inspection under čl. 35; then the scopes cross (statutory conditions vs licence and accreditation conditions) and specialis does not decide. |
| čl. 52 st. 1 (seven-member board for every institution) vs čl. 50 (private institutions' organs by statute); čl. 52 st. 4 (5/25) 'članova upravnog [odbora]' | dropped (specialis); mechanical | čl. 50 is the special rule for private institutions. Missing word: section 6. |
| čl. 71 st. 7 tač. a (conviction a ground to dismiss a dean) vs čl. 62 st. 1 tač. e (5/25: conviction ends the rector's term) | dropped | Different offices and bodies (the council and the dean; the rector's term); no situation governed by both. |
| čl. 156 st. 1 (six months to align general acts) vs st. 2 (60 days for the statute); čl. 70 st. 7, čl. 72 st. 8 (rules due 30 days after the 2022 entry into force) | dropped | st. 2 is the special rule for the statute. All periods run from 12/22's entry into force (15 July 2022, the eighth day after 7 July 2022) and could be met then; čl. 70 st. 7 and čl. 72 st. 8 are transitional time limits in permanent articles, read as addressed to councils existing in 2022 (a council formed later adopts its rules without that limit), not the BIH-0556 pattern: no amending law wrote them. |
| čl. 147 st. 2 and čl. 148 st. 2: the same fine for the responsible person (1,500–3,000 KM) though the institution's ranges differ | dropped | A legislative choice of ranges, not a defect of any kind. |

## 4. Considered and dropped

- čl. 58 st. 1 vs st. 2; čl. 78 st. 1 tač. d–e vs čl. 79 st. 5; čl. 78 st. 1 tač. a vs čl. 92 st. 2; čl. 14 st. 2 vs st. 3;
  čl. 13 st. 1 and čl. 100 (foreigners under the same conditions) vs čl. 13 st. 2 (different tuition); čl. 107 st. 1 vs st.
  2; čl. 128 st. 3 vs st. 4: specialis within the act (recorded against FW where the special rule departs from it).
- čl. 62 st. 7 (5/25: a person dismissed early never again holds the function) vs FW čl. 18 st. 5: an eligibility bar, as
  the TK pension bar the parent did not record (mh-167 C8); noted in C1.
- čl. 57 st. 2, čl. 58 st. 1, 4 vs FW čl. 18: the same words; further conditions by founding act and statute (st. 4) are
  allowed (FW names a necessary condition only; čl. 63 st. 2).
- čl. 52 st. 1, 3 vs FW čl. 15 st. 1: 4 of 7 founder members ≥ one third; the other three by the senate on a public
  competition. Government appointing for the canton as founder: FW does not say which organ of a public founder appoints
  (BIH-0269). Rector and senate members barred from the board (čl. 52 st. 8): FW silent.
- čl. 55 st. 1 (senate: academic staff and students): FW čl. 16 st. 1; no BIH-0670 shape. 19/26 removed the vice-rector's
  seat without a vote (čl. 60 st. 4): nothing left to compare.
- čl. 60 st. 1 (vice-rector 'imenuje senat na obrazloženi prijedlog rektora') vs FW čl. 16 st. 2 ('bira rektora i
  prorektora'): the senate elects in both; the rector's proposal is an added step.
- 15/24 authentic interpretation (pravilnik o radu adopted by the board, čl. 54 tač. b, not by the senate, čl. 56 st. 2 tač.
  d): 5/25 wrote it in; čl. 54 tač. b now names the pravilnik and čl. 56 st. 2 tač. d is limited to academic questions;
  both match FW čl. 14 st. 2 and čl. 16 st. 2. No conflict before or after (the interpretation applies from the day the
  provisions apply).
- čl. 79 st. 1–2, 5 (public competition for all titles, including promotion and re-election) vs FW čl. 34: consistent, no
  BIH-0662 shape. čl. 79 st. 3–4 (engaging an already elected teacher without employment for lack of staff): not an
  election.
- čl. 80 st. 1–2 (early election to a higher title) vs FW čl. 28: assistants and senior assistants face no period in FW;
  a re-elected docent has served a full period (no BIH-0279 shape).
- čl. 83 tač. b–f, čl. 84–86 vs FW čl. 28–31: equal or stricter (čl. 84 tač. a adds a period as associate professor; čl.
  86 adds 'nakon sticanja zvanja predavača', 'u periodu od posljednjeg izbora'). čl. 83 tač. f (assistant: first cycle with
  240 ECTS or a second-cycle degree) vs FW 'odgovarajući univerzitetski stepen sa najmanje 240 ECTS bodova': a second-cycle
  degree carries 300 with the first (čl. 118 st. 1 tač. b). čl. 84 tač. a drops FW čl. 29's 'značajno' ('koji su
  doprinijeli razvoju kulture i umjetnosti'): an open term on both sides, too weak.
- čl. 93 st. 1–2 (employment ends at the end of the academic year of 68 for teachers, of the calendar year of 65 for other
  staff) vs ZOR čl. 94 tač. c ('kad radnik navrši 65 godina života i 15 godina staža osiguranja …, ako se poslodavac i
  radnik drugačije ne dogovore'): ZOR čl. 1 yields to other laws ('ako drugim zakonom ili međunarodnim ugovorom nije
  drugačije određeno') and ZDK čl. 94 st. 2 applies ZOR 'ako ovim zakonom nije drugačije uređeno': an express clause on
  both sides. čl. 88 st. 2 (internal notice for advancement of non-teaching staff) vs ZOR čl. 20a st. 2 (public notice for
  'prijem u radni odnos'): advancement within employment is not hiring; and ZOR čl. 1.
- čl. 93 st. 1 vs FW čl. 33 st. 1–2 ('redovni profesor trajno', indefinite contract): an age limit of employment is not a
  period of election.
- čl. 16 st. 2 (property the founder provides for founding and work is the founder's unless the founding act says
  otherwise) vs FW čl. 19 st. 2 (budget money, own income, tuition 'pripadaju visokoškolskoj ustanovi'): the BIH-0340
  (Brčko, intra-act, candidate) shape across orders. Not proposed: BIH-0340's doubts (1) 'pripadaju … i troše se u skladu
  sa … finansijskim planom' may mean only that the institution keeps and spends the money, and (2) 'imovina … obezbijeđena
  od osnivača za osnivanje i rad' may mean founding capital and property in kind, apply with more force across orders, and
  ZDK has no money provision of its own to set against čl. 16 st. 2. The parent may add it as a variant of BIH-0340.
- čl. 121 st. 3–5 (a new programme at a public institution launched by Government decision with the Ministry of Finance's
  opinion; request by 31 December) vs FW čl. 11 ('Ne može se uskratiti ili ograničiti sloboda visokoškolskim ustanovama da
  … nude studijske programe') and čl. 22: a new programme needs licensing and accreditation under FW itself (čl. 49; ZDK
  čl. 30 st. 2 lists the programmes in the licence) and public funding from the founder; as TK's Government consents were
  dropped (mh-167). Not proposed; the strongest of the dropped FW pairs.
- čl. 119 st. 1–2, čl. 150 tač. g (the minister's 'Pravilnik o korištenju akademskih titula, te sticanju naučnih i stručnih
  zvanja') vs FW čl. 6 st. 4–5 (the Council of Ministers' Pravilnik of the same name): a cantonal rulebook can comply; at
  most a competence question and a law_vs_bylaw one if its content departs (as mh-167 dropped).
- čl. 142 st. 3 (senate sets tuition with the Government's consent), čl. 13 st. 2 (founder may set a different tuition for
  foreigners) vs FW čl. 19 st. 1 ('Osim ako zakonom nije drugačije propisano … određuje i ubire školarinu'): FW yields.
- čl. 43 (recognition of foreign qualifications by the institutions under the minister's rulebook) vs FW čl. 45 (CIP
  recommends to cantonal ministries): FW does not say who recognises; a recommendation can be followed.
- čl. 44 (nullity of diplomas: the Ministry, or the institution for plagiarism) vs FW čl. 55 st. 1 (revocation only in
  circumstances in the statute): nullity of an act issued without authority or in breach of the law is not revocation (as
  mh-167).
- čl. 11 (study organised in Bosnian, Croatian and Serbian, both scripts) vs FW čl. 22 ('odrediti kao službeni jezik, ili
  službene jezike, jedan ili više jezika konstitutivnih naroda'): ZDK names the languages of study; an institution that
  designates one official language and teaches in it honours both.
- čl. 99 st. 3 (entrance or aptitude exam for the first cycle) vs FW čl. 7 st. 1 (access for all with four-year secondary
  school): selection among those with access (FW čl. 8 st. 2 itself speaks of 'prijemnog ispita').
- čl. 107 st. 2 tač. c (full-time status ends when a first-cycle student takes employment) vs FW čl. 41 st. 2: FW's grounds
  are not exhaustive ('može prestati i ako', 'prestaje i kada'); čl. 63 st. 2.
- čl. 152 st. 3 (pre-Bologna magistarski and doctoral procedures to finish by 31.12.2022) vs FW čl. 59 st. 2–3: on MH-146's
  reading of FW st. 3 the 2022 limit is far above the floor (remaining years plus two from 2007); possible to meet after
  15 July 2022.
- čl. 65 st. 5 (organisational units have no legal personality), st. 6 (units 'sa posebnim statusom'): no legal
  personality granted; no BIH-0566 shape.
- čl. 33 st. 2 (Ministry's three outcomes, no Agency recommendation mentioned) vs FW čl. 49 (Agency's recommendation):
  silence on a step, not a collision.
- čl. 128 st. 3 (carry up to 12 ECTS or two subjects into the next year) with čl. 117 st. 1 (60 ECTS ≈ a 40-hour week) and
  čl. 138 st. 2 ('Maksimalno sedmično opterećenje studenata iznosi 40 sati'): 72 ECTS would be 48 hours on the ECTS
  average, but ECTS hours are an estimate ('optimalnog radnog opterećenja', čl. 2 tač. h) and a carried subject need not be
  attended again; a measure against a measure, unsupported, not proposed.

## 5. Techniques

- **semantic**: every article read and compared within the act and against FW (section 1); the ZOR provisions ZDK cites.
  Results: C1–C6, C8; drops in sections 3–4.
- **finite_case**: closed lists enumerated: titles (čl. 77 = FW čl. 27), election periods (čl. 78 = FW čl. 33 item by item;
  the departures are elsewhere: čl. 79 st. 5 → C3, čl. 92 st. 2 → C5), minimum conditions (čl. 83–86 vs FW čl. 28–31: only
  'ili komentorstvo' → C4), board composition (čl. 52 st. 1, 3, 8), senate (čl. 55), grounds for the end of a mandate and
  for dismissal (čl. 62 st. 1 tač. a–e, st. 2 tač. a–e; čl. 62a st. 3 tač. a–d, st. 5 tač. a–k, st. 7 tač. a–b: every
  irregularity is lighter or grave by st. 2, the board classifies, st. 8; a lighter one leads to st. 4 measures and to
  dismissal only after non-compliance, st. 7 tač. b; a grave one to dismissal or, exceptionally, st. 6 measures: complete),
  grounds for ending an institution (čl. 28 st. 1), accreditation outcomes (čl. 33 st. 2 tač. a–c: tač. b defers the
  decision, so every request has an outcome), student status (čl. 107 vs FW čl. 41), grades (čl. 130 st. 3–4: 5 fails, 6–10
  pass, complete), public documents (čl. 41 st. 2). No gap, no dead rule.
- **threshold_grid**: provisions with counts, periods, shares and ECTS against thresholds. Groups of two or more provisions
  sorting the same cases by the same measure:
  - **G1 rector mandates** (C1): ZDK čl. 58 st. 1 'na mandat od četiri godine, i može biti ponovo izabran', čl. 58 st. 2
    'na dva uzastopna mandata', čl. 157 st. 2 'računaju se kao prvi mandat'; FW čl. 18 st. 5 'na mandat od četiri godine i
    može biti ponovo izabran'. Measure: consecutive mandates already served n (0, 1, 2, …): n = 0, 1 both allow election;
    n ≥ 2 FW allows, ZDK forbids. Endpoint word 'dva uzastopna'.
  - **G2 re-elections in the same title** (C3): ZDK čl. 78 st. 1 tač. d–e 's mogućnošću ponovnog izbora', čl. 79 st. 5
    'pravo na jedan reizbor'; FW čl. 33 st. 1 's mogućnošću ponovnog izbora'. Measure: earlier re-elections k in the title:
    k = 0 both allow; k ≥ 1 FW allows, ZDK (cap reading) forbids. Endpoint word 'jedan'.
  - **G3 time in an associate title** (C5): ZDK čl. 78 st. 1 tač. a 'četiri godine bez mogućnosti reizbora', tač. b 'pet
    godina … isključivo ako postigne stepen trećeg ciklusa', čl. 92 st. 2 'najduže 36 mjeseci od dana isteka izbornog
    perioda'; FW čl. 33 st. 1, 4. Measure: months in the title: assistant (48, 84] and senior assistant without doctorate
    (60, 96] allowed only by ZDK, and only during a declared state.
  - **G4 term of senate-appointed board members** (C2): ZDK čl. 52 st. 5 'vezan za mandat članova … koje imenuje osnivač',
    čl. 53 st. 4 'do isteka mandata aktuelnog upravnog odbora'; FW čl. 15 st. 2 'na mandat od četiri godine'. Measure:
    months of the term: any value below 48 fails FW; ZDK fixes it below 48 whenever the senate appoints after the founder.
  - **G5 ECTS** (no collision): ZDK čl. 118 st. 1 tač. a 'najmanje 180 odnosno 240', tač. b '60, odnosno 120 … u zbiru sa
    prvim ciklusom nosi 300', tač. c '180', st. 2 '30', st. 3 'za farmaciju sa 300 …, a za medicinu sa 360'; FW čl. 5 st.
    1–3 (the same values, medical group 'do 360'). Same cases, same measure, the values coincide; 300 and 360 are within 'do
    360'. ZDK has no integrated-programme rule (no BIH-0667 shape).
  - **G6 student share of the senate**: ZDK čl. 55 st. 3 'Najmanje 15%'; FW čl. 16 st. 4 'Najmanje 15 %': equal (the
    'sva tri' words are C7, not a threshold).
  - **G7 board size and founder share**: ZDK čl. 52 st. 1 'sedam članova … četiri predstavnika iz reda osnivača'; FW čl.
    15 st. 1 'između sedam i jedanaest članova od kojih najmanje jednu trećinu imenuje osnivač': 7 ∈ [7, 11], 4/7 ≥ 1/3.
  - **G8 remedy periods** (dropped, section 3): ZDK čl. 26 st. 2 'koji ne može biti manji od jedne godine', čl. 35 st. 2 'ne
    duži od šest mjeseci', čl. 146 st. 3 and st. 7 tač. a 'primjeren rok'. Same measure, disjoint intervals at 6/12 months,
    but on this reading they sort different procedures (periodic check, inspection-based licence withdrawal, inspection);
    a grid only if the parent takes the wide reading of čl. 26 st. 2.
  - **G9 age limits** (settled by express clauses, section 4): ZDK čl. 93 st. 1 '68 godina', st. 2 '65 godina'; ZOR čl. 94
    tač. c '65 godina života i 15 godina staža osiguranja'.
  - Single provisions, nothing to compare: čl. 23 st. 2 ('najmanje jednu polovinu'), st. 4 ('5 godina'), čl. 26 st. 1, čl.
    33 st. 1, 3, 4, čl. 36 st. 3, čl. 52 st. 4 (15 days), st. 6 (three months), čl. 62 st. 2 tač. c ('dužem od tri
    mjeseca'), st. 3 (two days), čl. 62a st. 10 ('ne može biti kraći od osam dana'), čl. 71 st. 7 tač. d, čl. 79 st. 7 (one
    year), čl. 80 st. 4–6 (30, 15, 30 days), čl. 90, 91, čl. 104 st. 3 (6 / 12 months), čl. 119 st. 5 tač. c–d, čl. 121 st.
    5, čl. 128 st. 3–4, čl. 129 st. 2, čl. 138 st. 2, čl. 150–151 (12 months), čl. 152 st. 3, čl. 156 st. 1–2. Fines (čl.
    147–149): ranges for the misdemeanour court, not colliding duties.
- **dead_rule**: every rule's conditions read; none can never hold. čl. 92 st. 1 ('naučna zvanja') has cases (a teacher
  with a scientific title, čl. 74 st. 3). čl. 14 st. 3 has cases under ZDK (C6 is against FW). čl. 62 st. 5's 'st. (1)'
  is a wrong reference, not a dead rule (st. 2's grounds apply).
- **impossible_duty**: C7 (čl. 55 st. 3, 'sva tri studijska ciklusa', for a public college). BIH-0556 pattern searched: the
  edit list's insertions by 5/25, 12/26 and 19/26 (čl. 52 st. 4 'u roku od 15 dana od dana imenovanja', st. 6 'tri mjeseca
  prije isteka mandata', čl. 62 st. 3 'u roku od dva dana od dana prijevremenog razrješenja', čl. 80 st. 4–6, čl. 121 st. 5
  'najkasnije do 31.12. tekuće godine', čl. 62a st. 4 tač. b, st. 7 tač. b, st. 10) count from events or calendar dates;
  none counts 'od dana stupanja na snagu ovog zakona'. The base text's periods from 'stupanja na snagu ovog zakona' (čl. 70
  st. 7, 72 st. 8, 150, 151, 156 st. 1–2) are 12/22's own and could be met from 15 July 2022; čl. 152 st. 3 (31.12.2022)
  left five and a half months. The amending laws' own transitional articles are not in corpus (could not be checked).
- **definition_defect**: `python3 scripts/corpus/definitions.py corpus/canton-zenicko-dobojski/zakon-o-visokom-obrazovanju`
  found 6 definitions (čl. 4, 30, 32, 82 st. 1–2, 139), no circles, no same-term pairs; it does not parse čl. 2's lettered
  list, which was read by hand: tač. a 'akademsko osoblje' (5/25; against čl. 9 tač. g, 48 tač. f: section 3), tač. i
  'izborni period', tač. k 'mandat', tač. l 'novi studijski program' (with čl. 121 st. 2), tač. m 'rukovodne funkcije'
  (with čl. 49 st. 4), tač. n 'standardi i normativi' (with čl. 23 st. 1: section 3), tač. o–p. Also čl. 14 st. 2–4
  (university, college; C6, C7) and čl. 65 st. 1–3. Each term has one definition in its scope; none unsatisfiable or
  indeterminate. None recorded.
- **gap**: express domain, čl. 1: 'Ovim zakonom uređuju se sistem, uslovi i način obavljanja djelatnosti visokog
  obrazovanja, finansiranje, kao i druga pitanja od značaja za obavljanje ove djelatnosti na području Zeničko-dobojskog
  kantona'. Matters left open after 5/25 (who adopts the enrolment policy; the senate's procedure for dismissing the rector)
  are left to the statute (čl. 48 tač. t, u; čl. 54 tač. n; čl. 55 st. 2) or covered by the senate's general competence
  for academic questions (čl. 56 st. 1); ZUP for student decisions (čl. 108 st. 2); FW and the Zakon o ustanovama
  subsidiarily (čl. 155). None proposed.
- **temporal_scope**: 12/22 published 7 July 2022, in force 15 July 2022 (eighth day, čl. 159; reckoned); 15/24 interprets
  čl. 54 tač. b and 56 st. 2 tač. d from the day they apply; 5/25, 12/26, 19/26 in force on the eighth day after
  publication (meta; days not given). One version read. C2 rests on 5/25 (čl. 52 st. 5, 53 st. 4); the others on 12/22
  text. The rector's dismissal: 5/25 st. 3–4 and tač. m (senate on the board's proposal, the board if the senate does not
  act within 15 days) applied from 5/25 to 12/26, then replaced by čl. 62a; no carry-over clause in corpus; no pair across
  the versions is claimed. FW 2007/2009; posterior does not cross orders. Spent transitional articles: čl. 152 st. 3, 156,
  157 st. 3, 158 st. 1 (bylaws of čl. 150 due 2023).
- **joint_compliance**: composition rules checked by hand: board čl. 52 st. 1, 3, 8 with čl. 49 st. 5 (gender) and FW čl.
  15 st. 1 (7 = 4 + 2 + 1; senate members, rector, vice-rectors and unit heads excluded; students outside the senate
  exist); senate čl. 55 st. 1, 3 with čl. 59 st. 2 (rector not chair) and FW čl. 16 st. 1, 4 (satisfiable at a university;
  at a public college the 'sva tri' requirement fails alone: C7, recorded as impossible_duty); council čl. 70 st. 1–3, 6
  (all teachers, one associate per department, students; chair not dean, vice-dean, associate or student); institute
  council čl. 72 st. 3, 7; Ministry commission čl. 22 st. 2 (five: university teachers and at least one founder
  representative); expert commission čl. 19 st. 2; čl. 49 st. 4 (one managerial function, unless the founding act says
  otherwise) with čl. 2 tač. m and čl. 70 st. 2 (membership is not a function). All satisfiable together except C7; no
  tool run.

## 6. Mechanical, not recorded

- čl. 14 st. 3 'Izuzetno od stava (1)' (the rule is st. 2).
- čl. 30 st. 3 'Kriterije iz stava (1)' (st. 1 defines the licence; the licensing criteria are meant).
- čl. 129 st. 4 'mimo rokova utvrđenih u stavu (2)' (the time limit for the request is st. 3; st. 2 has the maximum of a
  year).
- čl. 28 st. 5 'iz razloga utvrđenih u tački a), b) i e)' without 'stava (1)'.
- čl. 52 st. 4 (5/25) 'članova upravnog iz stava (3)' ('odbora' missing).
- čl. 62 st. 5 'razloga navedenih u stavovima (1) i (2)' (st. 1 lists how a term ends).
- čl. 62 st. 6 'Postupak razrješenja prorektora i uređuje se statutom' (5/25 čl. 9 st. 7 deleted 'rektora,' and 'direktora
  visoke škole' and left 'i').
- čl. 92 heading 'akademska zvanja' (5/25) against st. 1 'izbor u naučna zvanja'; čl. 9 tač. g and čl. 48 tač. f still name
  scientific and research titles after 5/25's čl. 2 tač. a.
- čl. 2 tač. a ends in a full stop among items ending in semicolons, as 5/25 printed it; čl. 54 tač. m and čl. 62 st. 1 tač.
  d keep their punctuation as the amending laws left it (meta notes).
- čl. 92 st. 2 'visokoškoske ustanove'; čl. 83 tač. b 'namanje'; čl. 154 st. 2 'iz stav (1)'; čl. 126 st. 3 'moze'.
- čl. 79 st. 5 lists 'redovni profesor' among the titles one fails to be promoted to and 'saradničko zvanje' for re-election
  (read as the higher titles, section 2 C3).

## 7. Coverage

All 160 entries read in full (čl. 1–159, 62a; čl. 63 empty, repealed), all 66 articles of FW, the state accreditation
decision in full, and ZOR čl. 1, 20a, 94. Not available in corpus, and therefore not used: the text of the 15/24 authentic
interpretation (only the meta note); the amending laws' own transitional and final articles and the publication days of
5/25, 12/26, 19/26; the earlier ZDK law 6/09 and its amendments; the Government's Standardi i normativi and the minister's
rulebooks (registrar commission, accreditation, new programmes, titles). Ambiguities are stated in the candidates' doubts
(C1 the number-of-terms reading, C2 replacement terms, C3 'pravo na jedan reizbor' as cap or floor, C4 co-mentorship, C5
emergency extension, C7 the literal 'sva tri', C8 'imenuje') and in section 3 (čl. 26 / 35).

## Parent session's decisions (MH-176)

Reread against the articles. Recorded: C1 as **BIH-0701**, C2 as **BIH-0702**, C3 as **BIH-0703**, C4 as **BIH-0704**,
C5 as **BIH-0705**, C6 as **BIH-0706**, C7 as **BIH-0707** (impossible_duty, on the literal words), C8 as **BIH-0708**.
The remedy-period pair (čl. 26 st. 2 / čl. 35 st. 2) stays dropped on the narrow reading (different procedures). The
groups G1–G4 pair the canton law with the framework law and fix the conduct (terms, mandates), so they are recorded by
reading, not on a grid.
