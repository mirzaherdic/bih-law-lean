# MH-167: Tuzlanski kanton, Zakon o visokom obrazovanju: what was compared, proposed, dropped and left

## 1. Read in full

- `corpus/canton-tuzlanski/zakon-o-visokom-obrazovanju/` (ZVO): Zakon o visokom obrazovanju, Službene novine
  Tuzlanskog kantona 21/21 – prečišćeni tekst, 22/21 – autentično tumačenje, 5/22, 11/22, 16/22, 5/25, 14/25 (meta.json;
  amendments applied by `scripts/corpus/amend.py`, not an official consolidated text as a whole). All 179 entries read with
  `show.py articles`: čl. 1–175 with 31a, 75a, 150a, 150b. Definitions, scope and transitional articles first (čl. 1, 2,
  13, 16–18, 153–175), then the rest in order. meta.json notes and the edit list
  `scripts/corpus/amendments/canton-tuzlanski-zakon-o-visokom-obrazovanju.json` read for what 5/22, 11/22, 16/22, 5/25
  and 14/25 wrote (the amending laws' own transitional and final articles, 16/22 čl. 22–27 and 14/25 čl. 37–40, are not
  applied and not in corpus; the text of the 22/21 authentic interpretation is not in corpus either, only the meta.json
  note on it).
- `corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` (framework): Okvirni zakon o visokom
  obrazovanju u Bosni i Hercegovini, Službeni glasnik BiH 59/07, 59/09, all 66 articles.
- For one witness: `corpus/fbih/zakon-o-penzijskom-i-invalidskom-osiguranju` čl. 40 (old-age pension conditions,
  which ZVO čl. 52 st. 4 refers to).
- Compared: the ZVO within itself, and against the framework article by article (titles čl. 27/73, election periods
  čl. 33/74, minimum conditions čl. 28–31/80–83, selection čl. 34/75, contracts čl. 33 st. 4/85, cycles and ECTS čl. 5/121,
  university definition čl. 10/čl. 2 dd, bodies čl. 12–18/44–63, student status and rights čl. 36–41/103–120, degrees
  čl. 53–55/32, 41, 135–137, transitional čl. 56–64/153–173). The Zakon o Univerzitetu u Tuzli is another reader's part
  and was not compared.
- Binding force: the framework binds cantonal higher education laws by čl. 63 st. 1 ('Zakoni Republike Srpske i
  kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama ovog zakona …'); čl. 63 st. 2 leaves to the
  cantons only 'pitanja … koja nisu regulirana ovim zakonom'. The ZVO itself never names the framework (searched
  'kvirn'). Every entity_vs_state candidate below carries the open question MH-149 recorded (whether the State could bind
  cantonal education law at all; BiH Constitution čl. III), as BIH-0280, BIH-0326, BIH-0328 and BIH-0335 do.

## 2. Proposed candidates (9)

Quotes verified with `python3 scripts/show.py article <dir> "<citation>"` (substring, whitespace aside), all OK.
TK = Zakon o visokom obrazovanju, Službene novine Tuzlanskog kantona 21/21 – prečišćeni tekst, 22/21 – autentično
tumačenje, 5/22, 11/22, 16/22, 5/25, 14/25. FW = Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini, Službeni
glasnik BiH 59/07, 59/09.

### C1. Promotion and re-election of academic staff by internal competition (TK čl. 75 st. 6, čl. 85 st. 1) vs selection of academic staff 'u svim slučajevima' by public competition (FW čl. 34)

- kind `duty_conflict`, scope `entity_vs_state`, severity guess: high (every promotion and re-election at a TK
  institution), subject to the binding doubt.
- Norms:
  - TK čl. 75 st. 6: "Izbor u više zvanje i reizbor akademskog osoblja provodi se objavljivanjem internog konkursa na način utvrđen statutom."
  - TK čl. 85 st. 1: "Radni odnos u javnoj visokoškolskoj ustanovi zasniva se putem javnog konkursa, odnosno javnog oglasa, izuzev u slučaju napredovanja ili reizbora."
  - TK čl. 75 st. 1 (contrast): "Izbor akademskog osoblja koje zasniva radni odnos na visokoškolskoj ustanovi vrši se javnim konkursom"; st. 2: "Konkurs iz stava (1) ovog člana obavezno se raspisuje i objavljuje u najmanje jednom dnevnom listu i na internet stranici visokoškolske ustanove."
  - FW čl. 34: "Izbor akademskog osoblja se u svim slučajevima vrši javnim konkursom, u skladu s kriterijima određenim zakonom, statutom visokoškolske ustanove i općeprihvaćenim standardima u datoj struci."
  - FW čl. 32 (that re-election and promotion are 'izbor'): "Prilikom izbora u isto ili više zvanje uzimaju se u obzir samo objavljeni radovi"
  - FW čl. 63 st. 1 (binding clause, as above).
- Addressee: the institution (senate, čl. 63 st. 1 tač. g; the council proposes, čl. 77 st. 6–9) running a procedure for
  election to a higher title or re-election; TK čl. 151 st. 1 tač. a fines an institution that does not run it 'u skladu
  sa odredbama člana 75'.
- Witness: a docent at the Univerzitet u Tuzli whose five-year period (čl. 74 st. 1 tač. d) ends in 2027 and who seeks
  re-election, or a docent who meets the conditions for vanredni profesor. TK čl. 75 st. 6 requires an internal
  competition, published internally as the statute says; FW čl. 34 requires a public competition 'u svim slučajevima'.
  The TK act sets the two apart (public: daily paper and website, čl. 75 st. 1–2; čl. 85 st. 1 exempts promotion and
  re-election from the public competition), so one competition cannot be both internal and public.
- Why the framework covers the case: it treats re-election and promotion as 'izbor u isto ili više zvanje' (čl. 32; čl. 57
  st. 2 'reizbor ili postupak izbora u isto zvanje'), and čl. 34 admits no exception.
- Priority: different legal orders, so neither specialis nor posterior orders them; no clause of either defers to the
  other; the framework's priority rests on čl. 63 st. 1 (binding doubt above).
- Doubts: (1) whether an 'interni konkurs' could be published so widely that it is in substance public (the TK text does
  not say how; the statute does, čl. 75 st. 6); read here as the act contrasts it with the public competition of st. 1–2
  and čl. 85 st. 1. (2) Binding force. Related, weaker and not claimed: čl. 75a st. 1 (14/25) lets a public institution
  'bez raspisivanja javnog konkursa' take over a title held at another public institution (the senate's 'Odluku o
  preuzimanju akademskog zvanja', st. 5); whether that is an 'izbor' in the sense of FW čl. 34 is unclear (it is framed as
  an engagement of someone already elected).

### C2. Contract of indefinite duration for academic staff on request (TK čl. 85 st. 3–4) vs fixed-term contract for the period of election (FW čl. 33 st. 4)

- kind `duty_conflict`, scope `entity_vs_state`, severity guess: medium (any member of academic staff below full
  professor who asks).
- Norms:
  - TK čl. 85 st. 3: "Ako je to za njega povoljnije, sa licem iz stava (2) ovog člana, na njegov zahtjev, zaključit će se ugovor o radu na neodređeno vrijeme, s tim da takav ugovor prestaje ukoliko lice nije steklo uslove za napredovanje u više akademsko zvanje ili nije reizabrano u isto zvanje."
  - TK čl. 85 st. 4: "rektor/direktor javne visokoškolske ustanove dužan je isti zaključiti najkasnije u roku od tri mjeseca od dana podnošenja zahtjeva"
  - TK čl. 85 st. 2 (the general rule it departs from): "Akademsko osoblje zaključuje ugovor o radu s visokoškolskom ustanovom na određeno vrijeme i to na period za koji je izabrano."
  - FW čl. 33 st. 4: "Akademsko osoblje zaključuje ugovor o radu s visokoškolskom ustanovom na određeno vrijeme, i to na period na koji je izabran."
- Addressee: the rector (or director) of a public institution concluding the employment contract.
- Witness: a docent elected in 2025 for five years (čl. 74 st. 1 tač. d) asks for a contract of indefinite duration; TK
  st. 3–4 oblige the rector to conclude it within three months; FW čl. 33 st. 4 requires a fixed-term contract for the
  period of election. One contract is either fixed-term or not.
- Priority: within the TK act st. 3 is the exception to st. 2 (specialis, no intra-act pair). Against the framework:
  different legal orders, no clause; čl. 63 st. 1.
- Doubts: (1) the TK indefinite contract ends when the person is not promoted or re-elected, so in substance it tracks the
  election; a certify session must decide whether FW 'na određeno vrijeme' is the legal form (a category of labour law)
  or only the tie to the period; read here as the form, since the framework names it. (2) Binding force. Control: the
  framework's own full professor pair (FW čl. 33 st. 2 vs st. 4) is rejected BIH-0366 (specialis), and TK čl. 74 st. 2
  copies FW čl. 33 st. 2: the witness is a docent, not a full professor.

### C3. Assistant and senior assistant kept in the title beyond the election period on their request: two and five more years (TK čl. 74 st. 5–6) vs assistant four years without re-election, senior assistant re-elected only with a third-cycle degree, contract only for the period of election (FW čl. 33 st. 1, 4)

- kind `duty_conflict` (TK 'će se … produžiti' is mandatory on request; BIH-0280, where USK says 'moguće je', is a
  `permission_conflict`), scope `entity_vs_state`, severity guess: low (as BIH-0280, for the same doubt).
- Norms:
  - TK čl. 74 st. 5: "Ako nije stekao uslove za izbor u više zvanje asistentu će se, na njegov zahtjev, period na koji je izabran produžiti za dvije godine."
  - TK čl. 74 st. 6: "Ako nije stekao uslove za izbor u više zvanje višem asistentu će se, na njegov zahtjev, period na koji je izabran produžiti za pet godina."
  - TK čl. 74 st. 1 tač. a: "asistent na period od četiri godine bez mogućnosti reizbora"; tač. b: "viši asistent na period od pet godina s mogućnošću ponovnog izbora ako postigne stepen trećeg ciklusa"
  - FW čl. 33 st. 1: "asistent na period od četiri godine bez mogućnosti reizbora; - viši asistent na period od pet godina s mogućnošću ponovnog izbora isključivo ako postigne stepen trećeg ciklusa"
  - FW čl. 33 st. 4: "Akademsko osoblje zaključuje ugovor o radu s visokoškolskom ustanovom na određeno vrijeme, i to na period na koji je izabran."
- Addressee: the institution (senate on the council's proposal, TK čl. 77 st. 6: 'produženje perioda na koji je izabran
  asistent, odnosno viši asistent').
- Witness: an assistant elected in 2022 for four years who by 2026 holds no second-cycle degree asks for the extension:
  TK st. 5 extends his period to six years; FW fixes four years without re-election and ties the contract to the period
  of election. Likewise a senior assistant without a doctorate kept ten years in all (TK st. 6), where FW allows a second
  period only with a third-cycle degree.
- Priority: within TK st. 5–6 are the special rule to st. 1 tač. a–b (no intra-act pair). Against FW: different orders;
  čl. 63 st. 1.
- Doubts: as BIH-0280: an extension of the period is not in form a re-election; the bar is drawn from FW st. 1 (fixed
  period) and st. 4 together. Binding force.

### C4. Mentoring condition for associate and full professor replaced by three further papers after two election periods without mentoring (TK čl. 80 st. 6, with čl. 77 st. 3; as changed by 14/25) vs mentoring as a minimum condition (FW čl. 28)

- kind `permission_conflict`, scope `entity_vs_state`, severity guess: medium.
- Norms:
  - TK čl. 80 st. 6: "U slučaju da kandidat pri izboru u zvanje vanrednog, odnosno redovnog profesora, nije mogao ispuniti uslov mentorstvo/komentorstvo kandidata za drugi, odnosno treći ciklus studija u dva izborna perioda u zvanju docenta, odnosno vanrednog profesora, uvodi se ekvivalencija odnosno supstitucija mentorstva/komentorstva sa tri dodatna naučna rada odnosno kliničke studije za područje medicine i zdravstvenih nauka objavljena/e u priznatim publikacijama"
  - TK čl. 77 st. 3: "U slučaju da kandidat pri izboru u zvanja nije mogao ispuniti uslov mentorstva/komentorstva za drugi, odnosno treći ciklus studija, uvodi se ekvivalencija odnosno supstitucija mentorstva/komentorstva."
  - TK čl. 80 st. 1 tač. b: "vanredni profesor: proveden najmanje jedan izborni period u zvanju docenta, te namanje pet naučnih radova objavljenih u priznatim publikacijama, objavljena knjiga i originalni stručni uspjeh kao što je projekat, patent ili originalni metod, sve nakon izbora u zvanje docenta te mentorstvo/komentorstvo kandidata za stepen drugog ciklusa"
  - FW čl. 28: "Minimalni uslovi za izbor akademskog osoblja u naučnonastavna zvanja na visokoškolskoj ustanovi su: … vanredni profesor: proveden najmanje jedan izborni period u zvanju docenta, te najmanje pet naučnih radova objavljenih u priznatim publikacijama, objavljena knjiga i originalni stručni uspjeh kao što je projekat, patent ili originalni metod, sve nakon izbora u zvanje docenta, mentorstvo kandidata za stepen drugog ciklusa … te uspješno mentorstvo kandidata za stepen drugog i trećeg ciklusa"
- Addressee: the senate electing (TK čl. 63 st. 1 tač. g; čl. 151 st. 1 tač. b fines elections contrary to čl. 80).
- Witness: a docent re-elected once (two periods, ten years), eight papers, a book and a patent since his election, no
  second-cycle mentoring or co-mentoring; TK čl. 80 st. 6 lets the senate elect him vanredni profesor with three papers
  in place of the mentoring; FW čl. 28 makes mentoring a minimum condition and names no substitute. Same shape for a full
  professor (third-cycle mentoring).
- Temporal: 14/25 (čl. 16) struck from st. 6 the reason 'iz razloga što … nije bio organizovan drugi, odnosno treći ciklus
  studija' (edit list), so since 14/25 the substitution needs no reason beyond two periods without mentoring; it is
  wider than the Brčko and USK rules certified as BIH-0335 and BIH-0278 (which needed 'objective reasons').
- Second, weaker limb (not the witness): 14/25 also wrote 'mentorstvo/komentorstvo' into čl. 80 st. 1 tač. a–b, so a
  candidate with only a co-mentorship meets the TK condition; whether a co-mentorship is a 'mentorstvo' of FW čl. 28 is
  a reading a certify session would have to take.
- Priority: different orders; čl. 63 st. 1. Doubts: 'nije mogao ispuniti' may be an open term (decided by the senate
  under the statute); the witness has two full periods, which is the only condition the text states. Binding force.

### C5. Deficiencies found at the periodic check: period to remedy them 'ne može biti manji od jedne godine', during which only first-year enrolment stops (TK čl. 26 st. 2–4) vs licence withdrawn, or a remedy ordered within 'ne … duži od šest mjeseci' and the licence withdrawn if it fails (TK čl. 28 st. 1–2, written by 16/22)

- kind `duty_conflict`, scope `amendment` (16/22 rewrote čl. 28 st. 1–2 and left čl. 26; `intra_act` if the parent
  prefers), severity guess: medium.
- Norms:
  - TK čl. 26 st. 1: "Ministarstvo najmanje jedanput u pet godina utvrđuje da li visokoškolska ustanova ispunjava uslove propisane ovim zakonom."
  - TK čl. 26 st. 2: "odredit će rok za otklanjanje utvrđenih nedostataka, koji ne može biti manji od jedne godine"
  - TK čl. 26 st. 3: "U roku iz stava (2) ovog člana ne može se vršiti upis studenata u prvu godinu studija"
  - TK čl. 28 st. 1: "Ako se nakon izdavanja licence i početka rada i obavljanja djelatnosti visokog obrazovanja na području Kantona utvrdi da je visokoškolska ustanova prestala ispunjavati propisane uslove za rad i obavljanje djelatnosti visokog obrazovanja … Ministarstvo će rješenjem oduzeti licencu."
  - TK čl. 28 st. 2: "Ministarstvo može visokoškolskoj ustanovi rješenjem naložiti otklanjanje istih, određujući istovremeno primjeren rok za njihovo otklanjanje, koji ne može biti duži od šest mjeseci. Ako visokoškolska ustanova ne postupi po nalogu Ministarstva, Ministarstvo će rješenjem oduzeti licencu."
- Addressee: the Ministry.
- Witness: at its five-yearly check (čl. 26 st. 1) the Ministry finds that a licensed, working institution no longer has
  half of the teachers it needs in employment (čl. 25 st. 3), a remediable deficiency. čl. 26 st. 2 obliges it to set a
  period of at least one year, during which the institution goes on working with only first-year enrolment stopped (st.
  3) and the ban comes only after the period (st. 4). čl. 28 st. 1 obliges it to withdraw the licence; st. 2 allows,
  instead, an order to remedy within at most six months. A period of one year or more is not an order st. 2 allows and is
  not a withdrawal; a period of at most six months, or a withdrawal, is not what čl. 26 st. 2–4 require. The two remedy
  periods are disjoint (≥ 12 months against ≤ 6 months).
- Why no priority rule settles it: both are provisions of one act. čl. 26 has the narrower trigger (the periodic check),
  which argues specialis; čl. 28 st. 1–2 is the later text (16/22, whose own date is not in corpus) and was widened by
  it: before 16/22 st. 1 began 'Ako se na osnovu inspekcijskog …' (edit list 'expect'), so the overlap with the Ministry's
  own periodic check is 16/22's. Later general against earlier special is the unsettled case of conflicts.md; no clause
  of either refers to the other.
- Doubts: (1) specialis may be held to settle it (čl. 26 governs findings of the periodic check, čl. 28 the rest); then
  reject with that reason. (2) A reader may say the Ministry can set the year and still withdraw the licence; read here
  as čl. 26 st. 3–4 giving the institution the year to remedy while working, so withdrawal before its end does not honour
  čl. 26. (3) čl. 26 also reaches an organisational unit, čl. 28 the institution: the witness is the institution. Grid
  note: same measure (remedy period), disjoint intervals; MH-158's Posavski pair (≥ 6 vs ≤ 6 months) met at 6, this one
  does not.

### C6. ECTS of integrated first-and-second-cycle programmes 'najmanje 300' over 'najmanje pet godina' (TK čl. 121 st. 3) vs the two cycles together carrying 300, with an exception only for the medical group up to 360 (FW čl. 5 st. 1, 3)

- kind `permission_conflict`, scope `entity_vs_state`, severity guess: low.
- Norms:
  - TK čl. 121 st. 3: "Integrisani studijski programi prvog i drugog ciklusa studija traju najmanje pet godina i njihovim završetkom se stiče najmanje 300 ECTS bodova."
  - TK čl. 121 st. 5 (the TK medical exception): "Iz odredbi stava (1) ovog člana izuzima se studij medicinske grupe nauka u prvom ciklusu koji se vrednuje za farmaciju sa 300 ECTS bodova a za medicinu sa 360 ECTS bodova."
  - FW čl. 5 st. 1: "drugi ciklus vodi do akademskog zvanja magistra ili ekvivalenta, stečenog nakon završenog dodiplomskog studija, traje jednu ili dvije godine, a vrednuje se sa 60 odnosno 120 ECTS bodova, i to tako da u zbiru s prvim ciklusom nosi 300 ECTS bodova"
  - FW čl. 5 st. 3: "Iz odredbi stava 1. ovog člana izuzima se studij medicinske grupe nauka u prvom ciklusu koji se vrednuje do 360 ECTS bodova."
- Addressee: the institution adopting the programme (senate, TK čl. 63 st. 1 tač. e, čl. 67 st. 4) and the Ministry
  licensing it (čl. 27).
- Witness: an integrated programme outside the medical group of 11 semesters and 330 ECTS (or 12 semesters and 360, e.g.
  veterinary medicine, which the TK classification puts among 'poljoprivredne nauke', čl. 2 st. 1 tač. nn): TK st. 3
  allows it; FW's sum of the two cycles is 300, and its only exception is the medical group.
- Shape and readings: as BIH-0328 (RS 'najmanje 300' vs FW '300', certified) and BIH-0540 (USK integrated medicine 'at
  least 360' vs 'up to 360'). Control: a five-year 300-ECTS integrated programme meets both. Doubts: FW knows no
  integrated programmes, so its sum rule is applied to a programme that is both cycles at once (as BIH-0540 did); whether
  a field is in the 'medicinska grupa nauka' is a classification the act does not make. Within TK, st. 3 is the special
  rule to st. 1 tač. b (no intra-act pair).

### C7. A university of arts may be founded if it offers all three cycles, without five programmes in three scientific areas (TK čl. 2 st. 1 tač. dd) vs 'univerzitet' limited to institutions with at least five programmes in at least three listed areas (FW čl. 10 st. 2)

- kind `permission_conflict`, scope `entity_vs_state`, severity guess: low (no such institution is known in TK).
- Norms:
  - TK čl. 2 st. 1 tač. dd: "koja realizuje najmanje pet različitih studijskih programa iz najmanje tri naučne oblasti prirodne nauke, tehničke nauke, biomedicina i zdravstvo, biotehničke nauke, društvene nauke i humanističke nauke, osim univerziteta u oblasti umjetnosti koji se može osnovati ako nudi akademske stepene sva tri ciklusa"
  - FW čl. 10 st. 2: "odnosi se na visokoškolsku ustanovu koja realizira najmanje pet različitih studijskih programa iz najmanje tri naučne oblasti – prirodne nauke, tehničke nauke, biomedicina i zdravstvo, biotehničke nauke, društvene nauke i humanističke nauke."
- Addressees: the founder (TK čl. 18, 20–22; the Assembly for a public one) and the Ministry issuing the licence, which
  fixes 'vrsta ustanove' (čl. 24 st. 5).
- Witness: a founder sets up a 'univerzitet' with first, second and third cycles in music and fine arts only. TK tač. dd
  allows it to be founded as a university; FW čl. 10 st. 2 limits the term to institutions with five programmes in three
  of the six listed areas, and arts is none of them, so an arts-only university can never meet it.
- Doubts: the permission sits in a definition article (read as a norm because of 'koji se može osnovati'); the framework's
  'ograničen je … odnosi se na' is read as a restriction on what may be founded and licensed as a university. Binding
  force.

### C8. Rector eligibility: a full professor who will meet the old-age pension conditions during the mandate (and one not permanently employed at that university) cannot be elected (TK čl. 52 st. 4, written by 16/22, and st. 2) vs a full professor meeting the title's conditions at that university may be elected and re-elected (FW čl. 18 st. 2, 5)

- kind `permission_conflict`, scope `entity_vs_state`, severity guess: low; the doubt is strong.
- Norms:
  - TK čl. 52 st. 4: "Za rektora univerziteta i direktora visoke škole ne može biti izabran nastavnik koji tokom trajanja mandata ispunjava uslove za starosnu penziju propisane Zakonom o penzijskom i invalidskom osiguranju"
  - TK čl. 52 st. 2: "Za rektora univerziteta može biti izabran nastavnik u naučno-nastavnom zvanju redovnog profesora koji je u stalnom radnom odnosu na univerzitetu na koji se prijavljuje."
  - TK čl. 54 st. 1: "bira senat na mandat od četiri godine i isti može biti ponovo biran"
  - FW čl. 18 st. 2: "Za rektora može biti izabran nastavnik u naučnonastavnom zvanju redovnog profesora koji ispunjava uslove za to zvanje na univerzitetu na kojem se prijavljuje."
  - FW čl. 18 st. 5: "Rektor, odnosno direktor bira se na mandat od četiri godine i može biti ponovo izabran."
  - Zakon o penzijskom i invalidskom osiguranju (Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26) čl. 40, for the witness only: "Pravo na starosnu penziju ima osiguranik kada navrši 65 godina života i najmanje 15 godina staža osiguranja"
- Addressee: the senate electing the rector (TK čl. 54 st. 1, čl. 63 st. 1 tač. f; FW čl. 18 st. 1).
- Witness: the rector of the Univerzitet u Tuzli, a full professor aged 63 in 2026 with 30 years of insurance, applies for
  re-election for 2026–2030; he turns 65 in 2028, during the mandate. TK čl. 52 st. 4 forbids electing him; FW čl. 18 st.
  2 and 5 make him eligible and re-electable. Second limb: a full professor of another BiH university who meets the
  title's conditions at Tuzla but is not employed there.
- Within TK: čl. 52 st. 4 is an eligibility condition narrowing čl. 54 st. 1 (specialis; no intra-act pair, see the
  mh-166 lead below).
- Doubts: (1) FW čl. 18 st. 2 may set a necessary condition only, leaving further conditions to cantonal law (čl. 63 st. 2;
  čl. 22 'izabrati svoja upravna i rukovodna tijela'); BIH-0326 took 'može biti ponovo izabran' as excluding a limit on
  the number of terms, but an age bar is a different kind of limit and the case for reading FW as exhaustive is weaker.
  (2) Binding force. Propose only if the parent accepts the BIH-0326 reading for eligibility as well.

### C9. Student who renewed the same year twice: full-time status ends, but on request he continues 'u statusu redovnog studenta koji se sam finansira' (TK čl. 117 st. 2–3) vs full-time status ends (FW čl. 41 st. 2)

- kind `permission_conflict`, scope `entity_vs_state`, severity guess: low.
- Norms:
  - TK čl. 117 st. 2: "Status redovnog studenta prestaje kada redovni student dva puta obnovi istu studijsku godinu i ne stekne uslove za upis u višu godinu studija."
  - TK čl. 117 st. 3: "Lice koje je izgubilo status redovnog studenta na javnoj visokoškolskoj ustanovi iz razloga utvrđenog u stavu (2) ovog člana, može na zahtjev nastaviti započeti studij u statusu redovnog studenta koji se sam finansira."
  - TK čl. 2 st. 1 tač. u: "Redovan student je student koji se finansira iz budžeta Kantona ili se samostalno finansira"
  - FW čl. 41 st. 2: "Status redovnog studenta prestaje i kada redovni student dva puta obnovi istu studijsku godinu i ne stekne uslove za upis u višu godinu studija."
- Addressee: the public institution deciding on the student's status; the student.
- Witness: a full-time student at a public TK institution renews his second year twice without meeting the conditions for
  the third; on request he goes on as a self-financed full-time student (TK st. 3, with st. 4–5 and tač. u, under which a
  self-financed student is still 'redovan'). FW čl. 41 st. 2 ends his full-time status.
- Doubts: (1) FW may only bar the status as it stood (in TK terms the budget-financed one), not a fresh full-time status;
  TK st. 3 draws its line at financing, which a certify session may accept. (2) FW does not say the status can never be
  regained; TK gives it back on request, without enrolment by competition, the moment it is lost. (3) Binding force.

## 3. Earlier leads, each dispositioned (`mh-166-tk-education.md`, "Zakon o visokom obrazovanju")

- **čl. 52 st. 4 (16/22) and the senate chair; pension condition vs unlimited re-election (čl. 54 st. 1); 22/21.**
  (a) Senate chair: 16/22 čl. 12 replaced the old st. 4 ('Rektor visokoškolske ustanove je po funkciji …', edit list) with
  the pension bar, so no provision now says who chairs the senate. Dropped: čl. 62 st. 5 and čl. 63 st. 5 leave the
  composition and 'Bliže odredbe o načinu rada senata' to the statute (a matter left to the statute, not a gap), and FW is
  silent. (b) čl. 52 st. 4 vs čl. 54 st. 1: dropped within the act, specialis (an eligibility condition narrowing the
  general permission to re-elect; one act, same rank). Against FW čl. 18: proposed C8 (low). (c) 22/21: per meta.json it
  interprets čl. 68 st. (9) of the law as published before the consolidation (limit on repeated appointments counted from
  the 7/16 entry into force); its text is not in corpus. The ZVO's limits on repeated appointment are čl. 71 st. 9 (dean,
  'sa mogućnošću još jednog imenovanja'), čl. 57 st. 2 and 4 (economic director, secretary general); the rector has none
  (čl. 54 st. 1). The interpretation most probably concerns čl. 71 st. 9; it touches neither the rector nor any framework
  rule (FW does not regulate deans; FW čl. 60 st. 2 is spent). Not a finding; which provision it now concerns stays open.
- **čl. 153 st. 1 a)–d) stale references; st. 2 from adoption, st. 1 from entry into force.** Mechanical: 21 st. (5) →
  st. (4) (16/22), 23 st. (9) → st. (10) (16/22), 24 st. (6) → st. (7) (14/25; st. (6) is now the change-of-premises rule),
  27 st. (10) → st. (13) (16/22); LINT on čl. 21 st. (5). Impossible duty (BIH-0556 pattern): none. čl. 153 names its base
  ('Zakona o visokom obrazovanju („Službene novine Tuzlanskog kantona“, broj: 7/16)'), as do čl. 154, 157–159, 161–169,
  172–173, so no period reads 'ovog zakona' against a later insertion; and no edit of 5/22, 11/22, 16/22, 5/25 or 14/25
  writes a period 'od dana stupanja na snagu' (edit list searched for 'stupanj', 'u roku', 'najkasnije'). 14/25 rewrote
  the bylaw clauses čl. 24 st. 7, čl. 27 st. 13, čl. 29 st. 2 ('Sva pitanja … uredit će se posebnim propisom'), whose own
  periods would be in 14/25 čl. 37 (not in corpus); čl. 153's one-year duty ran in 2016–2017 and was possible then. Whether
  any item of čl. 153 st. 1 names a provision inserted only after 7/16 cannot be checked: 7/16 and the amending laws up to
  17/21 are not in corpus. st. 2 (from 'donošenja', adoption) is spent and a difference of wording only.
- **Founder (Assembly vs Government: čl. 19–22, 34, 35, 48, 50, 60, 150).** Dropped. One pattern runs through the act:
  the Assembly founds a public institution (čl. 18 st. 3), consents to the need (čl. 20 st. 1), adopts the elaborate (čl.
  21 st. 1) and the founding act (čl. 22 st. 1); 'osnivač, odnosno Vlada Kantona za javnu visokoškolsku ustanovu' forms
  the expert commission, appoints the registrar commission and assesses its report (čl. 20 st. 2, 21 st. 2, 22 st. 1),
  adopts the status-change elaborate (čl. 34 st. 2), proposes the rector's dismissal (čl. 60 st. 3 tač. a); the Ministry
  is notified (čl. 60 st. 4); the founder decides on an acting rector in the exceptional case (čl. 60 st. 11). These are
  preparatory acts of the executive before the Assembly's decisions; no conduct is required by one and forbidden by
  another. čl. 48 st. 2 (five board members 'iz reda osnivača koje imenuje Vlada Kantona') against FW čl. 15 st. 1 ('najmanje
  jednu trećinu imenuje osnivač'): 5 of 9 exceed a third; the Government acts for the canton as founder under the Zakon o
  ministarskim, vladinim i drugim imenovanjima (čl. 48 st. 7); FW does not say which organ of a public founder appoints
  (BIH-0269 noted the same point for USK and rejected on other grounds). čl. 150 st. 1 tač. b ('bez prethodne saglasnosti
  osnivača i Vlade Kantona (član 19. stav (1)') names consents čl. 19 st. 1 does not ask for (the Assembly's): a fine
  whose wording does not match its duty, mechanical.
- **čl. 30 st. 6 (16/22): licence withdrawn only for missing st. (2), the new institutions' time limit.** Dropped. A
  sanction missing for existing institutions that miss st. (1)'s time limit is silence on a sanction, not a collision and
  not a gap (no express domain on sanctions; st. 4 still stops their enrolment in programmes without an accreditation
  request). The words 'ili ponovnu akreditaciju … u roku iz stava (2)' (st. 2 has no re-accreditation period) are
  mechanical.
- **čl. 121 st. 1 a)/b): 240 + 120 = 360, not '300 u zbiru'.** Dropped. One norm: 'jednu ili dvije godine … 60 odnosno 120'
  offers two values and 'i to tako da u zbiru s prvim ciklusom nosi 300' selects one (after 240 one year and 60, after 180
  two years and 120); no case requires both 120 and the sum. The words are FW čl. 5 st. 1's, read so by BIH-0328 (the sum
  rule governs over the in-order pairing). The ECTS candidate is C6 (st. 3, integrated programmes).
- **Fines: čl. 152 tač. h (one subject) vs čl. 150b tač. b (more than three); two or three without a fine; čl. 151 tač. e
  (plan realizacije); čl. 150b tač. a (čl. 25, minimum students, Ministry's consent).** Dropped. Penalty provisions for the
  misdemeanour court are not conflicting duties: whether two or three failed subjects are fined under tač. h for each
  subject, and how concurrence of tač. h and čl. 150b tač. b is handled, is for the general misdemeanour law (not in
  corpus), as in rejected BIH-0370. The two also describe different conduct (čl. 152 tač. h 'ne organizuje' under čl. 124
  st. 1; čl. 150b tač. b 'ne realizuje puni fond' under čl. 124 st. 2, which speaks of less than 80%). A fine whose cited
  article holds no matching duty (čl. 151 tač. e: čl. 138 st. 8 requires publishing only the nastavni plan; čl. 150b tač.
  a: the minimum number of students is in the Standards, not in čl. 25, and the law sets no Ministry consent) is not a
  conflict: mechanical.
- **čl. 25 st. 4, čl. 107 st. 4, čl. 70 st. 7, čl. 148 st. 5, čl. 82 st. 3, čl. 83 st. 4 references.** Mechanical (section
  6).
- **čl. 57 st. 1 and 5: the 'upravni odbor univerziteta' appoints officers of any public institution.** Mechanical: read as
  the institution's own board (čl. 51 tač. r gives it to the board 'za javne visokoškolske ustanove'); st. 5 'zaposlenih
  na univerzitetu' likewise. No public college exists in the act's own provisions that would make the duty impossible.
- **22/21 authentic interpretation (former čl. 68 st. (9)).** See the first item: open which provision; no finding.

## 4. Considered and dropped

- čl. 85 st. 2 vs st. 3; čl. 74 st. 1 tač. a vs st. 5; čl. 74 st. 1 tač. b vs st. 6; čl. 121 st. 1 tač. b vs st. 3; čl. 52 st.
  4 vs čl. 54 st. 1; čl. 117 st. 2 vs st. 3; čl. 104 st. 1 vs st. 3: specialis within the act (recorded against FW where
  the special rule departs from it).
- čl. 77 st. 1 (early promotion of a re-elected teacher or of a 'saradnik kojem je produžen izborni period') vs st. 4–5
  (early promotion of an assistant / senior assistant after at least three years): every case of st. 1 has served at
  least four (assistant) or five (senior assistant) years, so st. 4–5's three-year floor is met; both permit. Against FW:
  only vanredni needs a full period as docent (FW čl. 28), and a re-elected docent has one (no BIH-0279 shape).
- čl. 80 st. 8 (docent without teaching experience elected after a trial lecture) vs FW čl. 28 'pokazane nastavničke
  sposobnosti': a trial lecture assessed by the commission (st. 9–10) shows the ability; stricter or equal.
- čl. 44 st. 2 (statute adopted with the board's positive opinion and the Government's prior consent) vs FW čl. 12 st. 2:
  added consents can all be obtained (as MH-146 dropped the RS Ministry's consent).
- čl. 51 tač. p (fees with the Government's consent; for foreigners a Government decision, 14/25) vs FW čl. 19 st. 1 (the
  institution 'određuje i ubire školarinu'): FW čl. 19 st. 1 opens with 'Osim ako zakonom nije drugačije propisano', an
  express clause that yields.
- čl. 63 st. 1 tač. n, čl. 100 st. 1 (student numbers with the Government's consent) vs FW čl. 22 ('primati studente', 'u
  skladu s odredbama ovog zakona'): a consent added; FW sets no number.
- čl. 60 st. 6–9, 11 (acting rector appointed by the senate without competition; by the founder in the exceptional case)
  vs FW čl. 16 st. 2, čl. 18 st. 1 (the senate elects the rector on a public competition): an acting appointment for at most
  six months (st. 8) is not the election of the rector; čl. 60 st. 10 requires the competition for the new rector at the
  same session.
- čl. 48 st. 2 (student member appointed by the senate on the student body's proposal) vs FW čl. 15 st. 2 (public
  competition, four years): st. 2 requires a 'javne procedure' and st. 4 keeps four years (no BIH-0322 shape).
- čl. 135 st. 2 (the minister's 'Bliži propis o korištenju akademskih titula, te sticanju naučnih i stručnih zvanja') vs
  FW čl. 6 st. 4–5 (no titles beyond FW and the Council of Ministers' Pravilnik of the same name): a more detailed cantonal
  bylaw can comply; neither makes its body exclusive in words that bar the other; no title is granted by the ZVO that FW
  excludes. A competence question at most, not a conflict of norms.
- čl. 41 st. 1–4 (nullity of diplomas: the Ministry, or the institution on grounds the law lists) vs FW čl. 55 st. 1
  (revocation only on grounds in the statute, court review): nullity of a document issued without authority or in breach of
  the law is not the revocation of a conferred degree; the statute can carry the same grounds; upravni spor is the court
  review (st. 6).
- čl. 155 st. 4–7 (pre-Bologna postgraduate and doctoral students: finish by the end of 2020/2021, then status ends,
  continuation on paying an additional participation) vs FW čl. 59 st. 1–3: FW st. 3 lets institutions limit the right to
  the remaining years plus two, and MH-146 (#25) read its 'stavu 2.' as meant for st. 1; on that reading 2020/2021 is far
  above the floor. On the literal reading (st. 3 limits only st. 2) a pre-2007 magistarski student would have an unlimited
  right; too weak to propose against MH-146's reading. Open lead for the parent: if čl. 155 st. 4–5 were written by 17/21
  and 17/21 entered into force after 30 September 2021, the 'obavezu okončati … najkasnije do kraja akademske 2020/2021'
  would have lapsed before it existed; čl. 165 st. 3 (17/21) suggests 17/21 wrote at least the additional participation of
  čl. 155; neither 17/21's text nor its date is in corpus, so nothing is claimed.
- čl. 154 (selection procedures begun before 7/16 end under earlier rules) vs FW čl. 57 st. 3 (procedures begun before 2007
  end within a year): different procedures (TK: begun before 2016 under the 8/08 law); FW's are spent. The ZVO copies none
  of FW's 2008 deadlines (čl. 57 st. 3, 58, 60 st. 1, 61 st. 2, 63 st. 1, 64 st. 1), unlike the Posavski law; its own
  transitional periods run from 7/16, 5/17, 15/19, 9/20 and 17/21 and are spent or event-based.
- čl. 12 st. 2 (foreigners study under the same conditions) vs čl. 51 tač. p and čl. 98 st. 9 (separate fees for foreigners,
  same terms for listed neighbouring states): fees are the special rule; as MH-158 dropped.
- čl. 30 st. 2 (a new institution applies for institutional accreditation a year before its first generation) with čl. 31
  st. 4 (legitimacy check includes valid licences) and čl. 23 st. 2, čl. 27 st. 7: a licence can be obtained earlier than a
  year before the first generation (licences run five years, čl. 27 st. 8); no rule bars the request before students exist
  (unlike RS BIH-0336). Slow, not impossible.
- čl. 131 st. 6 (14/25: changes of the timetable published 'na način i u roku iz stava (2)', st. 2 being 'najkasnije pet
  dana prije početka realizacije nastave'): read literally a change during the semester could never be published five days
  before teaching began; read as the act transposes it, five days before the changed lessons. Not proposed: the
  transposed reading is the natural one for 'rok iz stava (2)' applied to a change, unlike the express 'od dana stupanja na
  snagu ovog zakona' of BIH-0556. čl. 134 st. 8 (teacher informs students 24 hours before a necessary change) and čl. 131
  st. 8: different addressees and acts; five days' publication satisfies 24 hours' notice.
- čl. 134 st. 7 ('u pravilu nije dopuštena') vs čl. 131 st. 6 ('iz opravdanih razloga'): compatible.
- čl. 130 (year from the first working day of October; 15 + 2 weeks; summer semester from the third Monday of February;
  'Ovjera i upis semestra traju do dvije sedmice') with čl. 109 st. 9–10 and čl. 110 st. 2 (corrective exam at least two
  weeks after the final): checked on the calendar: from 1 October, 17 weeks end by about 28 January, a corrective two weeks
  later and two weeks of ovjera still end before the third Monday of February (15–21 February) in any year.
- čl. 109 st. 8 (no final exam if semester points reach the pass mark) vs čl. 110 st. 1 (final exam after the semester):
  specialis.
- čl. 9 st. 3, čl. 23 st. 7, čl. 27 st. 4, čl. 48 st. 1–2, čl. 62 st. 4, čl. 75 st. 3–5, čl. 111 st. 3–4: composition rules,
  all satisfiable together (section 5, joint_compliance).

## 5. Techniques

- **semantic**: every article read and compared within the act and against FW article by article (section 1). Results:
  C1–C9; drops in sections 3–4.
- **finite_case**: the closed lists were enumerated: university and college titles (čl. 73 = FW čl. 27), election
  periods (čl. 74 vs FW čl. 33, item by item: only the extensions st. 5–6 differ → C3), minimum conditions (čl. 80–83 vs FW
  čl. 28–31: equal except mentoring/co-mentoring → C4), board composition (čl. 48), outcomes of accreditation (čl. 31a st.
  1: five/six/seven years, letter of expectation, refusal; st. 3 refusal grounds: 'najmanje jedan kriterij … neispunjen'
  or 'više od polovine … djelimično'; tač. b 'više od polovine … u potpunosti ili znatno … a svi ostali … djelimično').
  The Brčko BIH-0339 case (exactly half fully/substantially met, the rest partly) was checked: it meets neither tač. b
  (more than half) nor st. 3 tač. a (no failed criterion, not more than half partly); unlike Brčko, tač. a states no
  criteria condition for a first accreditation (only the re-accreditation indents look back to 'svi kriteriji … potpuno
  ili znatno ispunjeni' in earlier procedures), and st. 1 says one of the three outcomes is always fixed, so the case
  falls to tač. a (a first accreditation for five years) and has an outcome: no gap. For a first re-accreditation after an
  earlier procedure with a partly met criterion, tač. a indent 2 (six years) does not apply, and whether indent 1 (five
  years) does is a reading of 'prvi put'; the outcome is fixed by the Ministry on the Agency's recommendation (čl. 31 st.
  7–8) under the minister's rulebook (čl. 29 st. 2, not in corpus): left to that rulebook, not proposed. Also grades
  (čl. 107 st. 2), grounds for ending student status (čl. 117 st. 1 = FW čl. 41 st. 1).
- **threshold_grid**: provisions with amounts, counts, periods or percentages against thresholds:
  - Eligible, recorded: **čl. 26 st. 2** 'rok … koji ne može biti manji od jedne godine' (≥ 12 months) and **čl. 28 st. 2**
    'rok … koji ne može biti duži od šest mjeseci' (≤ 6 months), same cases (deficiencies of a licensed institution found by
    the Ministry), same measure: disjoint, every value fails one (C5). The triage listed them as two single-provision
    groups ('čl. 26/period', 'čl. 28/period'); they compare across articles.
  - Eligible, recorded: ECTS of programmes, **čl. 121 st. 1 tač. a** ('180 odnosno 240'), **tač. b** ('60 odnosno 120 … u
    zbiru … 300'), **st. 2** ('30 ECTS'), **st. 3** ('najmanje 300'), **st. 5** ('farmaciju sa 300 … medicinu sa 360')
    against **FW čl. 5 st. 1–3** ('najmanje 180 odnosno 240', '60 odnosno 120 … 300', 'do 360'): only st. 3 collides (C6;
    a grid over ECTS 300…360 in steps of 30 shows 300 meets both, 330 and 360 outside the medical group do not). The
    triage group 'čl. 121/period' (st. 1 tač. a 'najmanje tri i najviše četiri godine', st. 3 'najmanje pet godina', st. 6
    'do jedne godine') sorts different kinds of programmes (first cycle, integrated, lifelong learning without student
    status, st. 7): no two provisions sort the same programmes, no grid. A 3.5-year first cycle (7 × 30 = 210 ECTS against
    '180 odnosno 240') is excluded by the act; no norm permits it.
  - Eligible, no collision: triage group **čl. 77/period**: **čl. 77 st. 4** ('proveo u nastavi najmanje tri godine nakon
    izbora u zvanje asistenta') and **st. 5** ('najmanje tri godine nakon izbora u zvanje višeg asistenta') against čl. 74
    st. 1 tač. a–b (4 and 5 years), st. 5–6 (+2, +5) and čl. 77 st. 1: by hand over years 0–10: early election possible in
    [3, 4) for the assistant and [3, 5) for the senior assistant, regular election at the period's end, st. 1 only after a
    re-election or extension (≥ 4 / ≥ 5 years); no year where one provision forbids what another requires.
  - Bands, no grid needed: **čl. 107 st. 2** (95–100, 85–94, 75–84, 65–74, 55–64, 'manje od 55') with **čl. 109 st. 8** (no
    final exam at passing points) and **st. 4** ('najmanje 50% bodova … u toku semestra'): complete and disjoint on whole
    points; a fractional total (94.5) falls between bands, but the act does not say points are fractional and leaves the
    grading procedure to the statute (čl. 109 st. 13): no gap, no collision.
  - Penalty counts: **čl. 124 st. 2** ('na više od tri predmeta … manje od 80% nastave'), **čl. 150b st. 1 tač. b** ('na više
    od tri nastavna predmeta'), **čl. 152 st. 1 tač. h** ('na jednom nastavnom predmetu'): same measure (number of subjects),
    but the outcomes are a consequence for enrolment and fines, not colliding duties (section 3).
  - Single provisions, nothing to compare (triage): čl. 9 st. 3 tač. b, čl. 23 st. 4 and 7, čl. 24 st. 4, čl. 27 st. 4, čl.
    36 st. 3, čl. 62 st. 4 and 7, čl. 91, čl. 107 st. 2 tač. f, čl. 109 st. 4, čl. 124 st. 2, čl. 130 st. 3 and 6, čl. 134
    st. 6. Election-period values against FW čl. 33 compared item by item (C3).
- **dead_rule**: every rule's conditions read; none can never hold. čl. 2 st. 1 tač. dd's arts university is possible under
  the TK act (C7 is against FW). čl. 155 st. 6 (status ends if postgraduate study is not finished by 2020/2021) has cases.
- **impossible_duty**: the reading leads (event_deadlines) were all read: čl. 153, 157, 158, 159, 161, 162, 164–169, 172 count
  from named laws (7/16, 5/17, 15/19, 9/20, 17/21) or from events (čl. 157 st. 3, čl. 162 st. 2); all marked 'amended':
  false; none counts from 'ovog zakona' for a provision a later law wrote. The edit list shows no amending law of corpus
  writing such a period. None found. Open: čl. 155 st. 4–5 (see section 4), unverifiable without 17/21.
- **definition_defect**: definitions.txt questions for the ZVO: C3 «Akademske slobode» (čl. 7) `multiple_meanings?`: st. 1
  defines the plural as the institutions' freedoms (tač. a–b), st. 2 the singular 'Akademska sloboda na visokoškolskoj
  ustanovi' as each teacher's, associate's and student's freedom; the uses (čl. 6 tač. a, čl. 8 st. 2, čl. 149 st. 2–3
  'akademske slobode i autonomije visokoškolske ustanove i akademskog osoblja') take both together: satisfiable and not
  indeterminate in any use. «naučno polje» (čl. 2 tač. oo) and «uža naučna oblast» (tač. pp) against the research law's
  (other act): controls. Further reading: čl. 2 tač. nn lists six 'naučne oblasti' in the new names (medicina i zdravstvene
  nauke, poljoprivredne nauke, inžinjerstvo i tehnologija), tač. dd the old ones of FW čl. 10 (biomedicina i zdravstvo,
  biotehničke, tehničke nauke): one-to-one, so the count 'najmanje tri' is the same on either list; drafting, not a defect.
  čl. 2 tač. t ('Student je lice upisano na licenciranu visokoškolsku ustanovu') vs čl. 121 st. 7 (14/25: a person enrolled
  in a lifelong-learning programme 'nema status studenta'): st. 7 is the exception; čl. 98 st. 2 ties the status to
  enrolment in a study programme. None recorded.
- **gap**: express domain, čl. 1: 'Ovim zakonom uređuju se sistem, uslovi i način obavljanja djelatnosti visokog
  obrazovanja, finansiranje, kao i druga pitanja od značaja za obavljanje ove djelatnosti na području Tuzlanskog kantona'.
  Matters left open (who chairs the senate since 16/22, the rounding of points, the re-accreditation term after a partly
  met criterion) are left to the statute or to the minister's rulebook (čl. 29 st. 2, 45, 62 st. 5, 63 st. 5, 109 st. 13,
  125 st. 1) or to the Zakon o radu (čl. 96 st. 3) and ZUP (čl. 143): discretion or residual rules. The Brčko BIH-0339
  half-criteria case has an outcome here (čl. 31a st. 1 tač. a; see finite_case). None proposed.
- **temporal_scope**: amending laws applied: 5/22 and 11/22 (čl. 106), 16/22 (čl. 9, 20, 21, 23, 24, 27, 28, 29, 30, 31, 43,
  52, 59, 62, 67, 71, 80, 92, 96, 106, 155), 5/25 (čl. 106), 14/25 (many, incl. čl. 31, 31a, 75a, 80, 89, 101, 121, 124, 131,
  149–152, 155); their own transitional articles are not in corpus, nor their dates of entry into force (meta.json gives
  the issues, not the days). One version read. C5 rests on 16/22's rewriting of čl. 28 (the earlier wording 'Ako se na
  osnovu inspekcijskog …' known only from the edit list's 'expect'); C4 on 14/25's change of čl. 80 st. 6; C8 on 16/22's
  čl. 52 st. 4. Framework law 2007/2009, the ZVO later; posterior does not cross legal orders. Spent transitional articles:
  čl. 153–154, 157–159, 161–164, 166–169, 171–172 (all periods from 2016–2021). čl. 155 st. 2 applies until 2029/2030 (14/25
  changed the year). 22/21: see section 3.
- **joint_compliance**: composition rules read and checked by hand: čl. 9 st. 3 (Savjet of 7: 1 Ministry, 5 institutions of
  which at least 3 public, 1 economy; with one public institution its 3+ seats can all come from it), čl. 23 st. 7 (5: ≥ 3
  from the Agency's list, ≥ 1 Ministry), čl. 27 st. 4 (5: ≥ 3 academics, ≥ 1 Ministry), čl. 48 st. 1–2 (7–11, ≥ one third by
  the founder; public: 9 = 5 Government + 4 senate incl. one student; st. 5 exclusions; with FW čl. 15 st. 1 5/9 > 1/3),
  čl. 62 st. 4 (≥ 15% students from every cycle; statute fixes the size), čl. 70 st. 1, 5–7 (council: all teachers, a number
  of associates and students; minimum by statute), čl. 75 st. 3–5 (3 or 5, same or higher title, majority from the same
  field), čl. 111 st. 3–4 (president and two members, the examiner excluded), čl. 21 st. 3 tač. c (one third half-time
  teachers). All satisfiable together (floors with free totals or fixed totals that add up); no tool run.

## 6. Mechanical, not recorded

- čl. 153 st. 1 tač. a–d: čl. 21 st. (5) → (4), čl. 23 st. (9) → (10), čl. 24 st. (6) → (7), čl. 27 st. (10) → (13) after
  16/22 and 14/25 renumbered (LINT: čl. 21 st. 5).
- čl. 25 st. 4 'broj nastavnika iz stava (2)' (the number is in st. 3).
- čl. 107 st. 4 'Ocjena iz stava (1) tačka e)' (st. 2 tač. e).
- čl. 70 st. 7 'Na fakultetima/akademiji iz stava (6)' (st. 5, the minimum number, is meant).
- čl. 148 st. 5 'U izvještaju iz stava (2)' (the report is st. 4's).
- čl. 82 st. 3 and čl. 83 st. 4 apply čl. 80 st. (6)–(9) to college titles (st. 6, the mentoring substitution, has no object
  there; st. 10 on the commission's assessment is left out); čl. 83 st. 4 'nastavna zvanja' in the article on artistic
  titles; 'člana člana' (LINT).
- čl. 30 st. 6 'ili ponovnu akreditaciju … u roku iz stava (2)' (st. 2 sets only the new institution's first request).
- čl. 57 st. 1 and 5 'upravni odbor univerziteta', 'zaposlenih na univerzitetu' for any public institution.
- čl. 150 st. 1 tač. b 'bez prethodne saglasnosti osnivača i Vlade Kantona (član 19. stav (1)' (čl. 19 st. 1: the
  Assembly's consent).
- čl. 150b st. 1 tač. a cites čl. 25 for a minimum number of students and a Ministry consent (the number is in the
  Standards; no consent provision); tač. b 'puni fond' cites čl. 124 st. 2 (less than 80%).
- čl. 151 st. 1 tač. e 'plan realizacije nastave' under čl. 138 (st. 8 asks only for the nastavni plan).
- čl. 60 st. 2 'prije isteka perioda na koji je imenovan' (the rector is elected, st. 1 tač. b 'izabran').
- čl. 2 st. 1 tač. dd and nn: two nomenclatures of scientific areas (old FW names, new names).
- čl. 106 st. 5–9 mix Cyrillic and Latin, Bosnian and Croatian ('stavka', 'članka', 'proračunu') as 5/22 and 11/22 printed
  them; čl. 117 st. 4 'finasira'; čl. 9 st. 4 tač. e and čl. 151 tač. c full stops inside the list (kept as printed).
- 22/21 interprets 'čl. 68 st. (9)' by the pre-consolidation numbering (čl. 68 now has three paragraphs).

## 7. Coverage

All 179 entries read in full (čl. 1–175, 31a, 75a, 150a, 150b), and all 66 articles of FW. Nothing unreadable. Not
available in corpus, and therefore not used: the 22/21 authentic interpretation's text; 7/16 and the amending laws 10/16,
5/17, 15/17, 15/19, 9/20, 17/21 (only their consolidation in 21/21); the own transitional and final articles of 16/22 and
14/25 and the entry-into-force dates of 5/22, 11/22, 16/22, 5/25, 14/25; the Standardi i normativi and the minister's
rulebooks (licensing, accreditation, registrar commission). Ambiguous points are stated in the candidates' doubts
(C1 'interni konkurs', C2 the form of the contract, C5 specialis, C8 exhaustiveness of FW čl. 18 st. 2, C9 the
re-acquired status) and in section 4 (čl. 131 st. 6, čl. 155 st. 4–5, čl. 31a).


## Parent session's decisions (MH-167)

Reread against the articles. Recorded: C1 **BIH-0662**, C2 **BIH-0663**, C3 **BIH-0664**, C4 **BIH-0665**, C5
**BIH-0666**, C6 **BIH-0667**, C7 **BIH-0668**, C9 **BIH-0669**. Dropped: C8 (the rector's pension bar and permanent
employment against framework čl. 18 st. 2, 5): the framework names the title a rector must hold and allows
re-election, but nothing in it says that no further eligibility condition may be set, and čl. 63 st. 2 leaves what it
does not regulate to the cantons; BIH-0326's reading concerned a limit on re-election, not eligibility.
