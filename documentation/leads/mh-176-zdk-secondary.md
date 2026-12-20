# MH-176: Zeničko-dobojski kanton, Zakon o srednjoj školi: what was compared, proposed, dropped and left

## 1. Read in full

- `corpus/canton-zenicko-dobojski/zakon-o-srednjoj-skoli/` (Zakon o srednjoj školi, Službene novine
  Zeničko-dobojskog kantona 9/17, never amended; in force from 15 August 2017, the eighth day after publication on
  7 August 2017, čl. 177): all 177 articles, read in seven `show.py articles` pages. Scope and definitions (čl. 1–5),
  the penal chapter and the transitional and final articles (čl. 169–177) first, then čl. 6–168 in order. `meta.json`
  notes read (print slips kept as printed: čl. 141 st. 3 repeats st. 2; 'navede-nog' in čl. 167 st. 2).
- State framework laws, read in full: Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni
  glasnik BiH 18/03, čl. 1–61) and Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini
  (Službeni glasnik BiH 63/08, čl. 1–25).
- ZDK Zakon o osnovnoj školi (3/18), meeting articles only: čl. 3 tač. k (pripravnik), čl. 72 (hiring), čl. 76
  (fitness, prison term), čl. 82 (pripravnik); search hits read for čl. 93 st. 9, čl. 97 st. 3, čl. 98 st. 10, čl. 102
  st. 1 and 4, čl. 118 st. 2 (prison-term and service-years thresholds).
- FBiH Zakon o radu (26/16, 89/18, 23/20, 44/22, 39/24): čl. 1, 32, 33, 38, 47, 96, and čl. 94 tač. h (search hit).
- Tool output read: `python3 scripts/corpus/definitions.py <act>` (32 definitions, two same-scope pairs, two circles).
- Precedent read: findings on 18/03 (22) and 63/08 (7), the TK, ŽP and USK secondary findings, BIH-0559 in full;
  leads `mh-167-tk-secondary.md` (template), `mh-158-zp-secondary.md` (18/03 čl. 17 st. 2, čl. 51 st. 3),
  `mh-167-tk-adult-research.md` (63/08 čl. 11 st. 2), `mh-146-education-candidates.md` (upisnina, 63/08 fees).

## 2. Proposed candidates (2)

### Candidate A. Excellent pupils of technical, vocational and art schools exempt from the matura/final exam (ZDK) vs vocational education ends by taking the final exam/matura (63/08)

- **Title**: Pupils who finished every grade of a technical, vocational or art school with excellent success and
  exemplary behaviour are exempt from the matura or final exam (ZDK Zakon o srednjoj školi čl. 63 st. 2, čl. 67 st. 2,
  čl. 57 st. 2) vs secondary vocational education and training ends by taking the final exam/matura (state Okvirni
  zakon o srednjem stručnom obrazovanju i obuci čl. 11 st. 2).
- **Kind**: permission_conflict. **Scope**: entity_vs_state. **Severity guess**: low (as BIH-0559: the excellent
  pupils of every vocational, technical and art school each year; the collision is the missing exam, not a lost
  right).
- **Norms** (ZDK act `Zakon o srednjoj školi`, gazette `Službene novine Zeničko-dobojskog kantona 9/17`):
  1. čl. 63 st. 2: "Od polaganja mature se oslobađaju učenici koji su sve razrede u tehničkoj i srodnoj školi završili
     s odličnim uspjehom i imaju primjerno vladanje."
  2. Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini, Službeni glasnik BiH 63/08,
     čl. 11 st. 2: "Srednje stručno obrazovanje i obuka završavaju se polaganjem završnog ispita/mature."
  3. Same 63/08, čl. 2 tač. b: "Institucija srednjeg stručnog obrazovanja i obuke je srednja škola organizirana kao
     srednja tehnička i stručna škola, umjetnička škola, škole posebne namjene i druge vrste škola"
  4. ZDK čl. 67 st. 2: "Od polaganja završnog ispita se oslobađaju učenici koji su sve razrede u stručnoj školi
     završili s odličnim uspjehom i imaju primjerno vladanje."
  5. ZDK čl. 57 st. 2: "Od polaganja mature se oslobađaju učenici koji su sve razrede u umjetničkoj školi završili s
     odličnim uspjehom i imaju primjerno vladanje."
  6. ZDK čl. 5 st. 2: "Škole srednjeg stručnog obrazovanja i obuke se organizuju kao: srednja tehnička i stručna
     škola, umjetnička škola, škola posebne namjene i druge vrste škola"
  7. ZDK čl. 100 st. 2: "Učeniku koji je oslobođen polaganja mature, odnosno završnog ispita izdaje se diploma sa
     napomenom da je oslobođen."
  8. Same 63/08, čl. 24: "Svi zakoni u entitetu Republici Srpskoj, kantonima u Federaciji BiH i Brčko Distriktu BiH …
     bit će usaglašeni sa odredbama ovog zakona"
- **Reasoning.** Addressees: a ZDK secondary technical (čl. 4 st. 2 tač. c, čl. 58), vocational (tač. d, čl. 65) or
  art school (tač. b, čl. 55) and its pupil. ZDK: at the end of education in each the pupil takes the matura (čl. 63
  st. 1, čl. 57 st. 1) or the final exam (čl. 67 st. 1: "Na završetku obrazovanja u stručnoj školi polaže se završni
  ispit."), and the pupil who finished every grade with excellent success and exemplary behaviour "se oslobađa" of it
  (norms 1, 4, 5), receiving the diploma with a note of the exemption (norm 7): the act lets the pupil complete
  without the exam. 63/08 čl. 11 st. 2 makes the exam the way vocational education ends, for every institution of
  čl. 2 tač. b, which names technical, vocational and art schools; the ZDK act copies that list as its own (norm 6)
  and refers to 63/08 itself (čl. 29, čl. 32 st. 1, čl. 34 st. 2). Witness: a pupil of a four-year technical school
  in Zenica with excellent overall success (average at least 4,50, čl. 96 st. 2 tač. a) and exemplary behaviour in all
  four grades completes in June 2027 exempt from the matura. The ZDK act permits it; 63/08 has vocational education
  end by taking the matura. Control: a pupil with one grade 'vrlo dobar' overall takes the exam (no collision);
  gymnasium pupils (čl. 54 st. 2) are outside 63/08 čl. 2 tač. b.
- **Stronger than BIH-0559**: the ŽP exemption needed also a final paper graded 5, which raised the reading whether
  the paper is part of the exam; the ZDK exemption rests on success and behaviour only, so no part of any exam is
  taken.
- **Exceptions and priority.** No ZDK clause defers to 63/08 or the reverse. 63/08 čl. 11 st. 3 ("Pravila i procedure
  ocjenjivanja i ispitivanja određuju nadležne obrazovne vlasti") is read, as in BIH-0559 and its cross-check, as rules
  on how the exam is taken, not a power to dispense with it. Different legal orders, so neither specialis nor
  posterior (ZDK 2017 is later) orders them. 63/08 binds the cantons by its own terms (čl. 24; čl. 23 st. 2); whether
  the State could bind the cantons in education is the open question recorded for BIH-0559 (if it binds, the
  collision is genuine; if not, a divergence).
- **Doubts.** (1) The words 'završavaju se polaganjem' read as a requirement (as BIH-0559, certified). (2) Whether a
  ZDK art school is a VET institution: 63/08 čl. 2 tač. b and ZDK čl. 5 st. 2 both list 'umjetnička škola', so norm 5
  is kept; the witness is a technical school anyway. (3) The religious school exemption (čl. 76 st. 2) is left out:
  whether a religious school ('posebnom programu za stručno obrazovanje vjerskih službenika', čl. 74 st. 1) is a VET
  institution is unclear (TK precedent, MH-167 section 4). (4) The Ministry's rulebook on the matura and final exams
  (čl. 173 st. 2 tač. l) is not in corpus; a bylaw cannot remove a statutory exemption.

### Candidate B. 'Pripravnik' defined twice in the ZDK Zakon o srednjoj školi

- **Title**: 'Pripravnik' defined twice in the ZDK Zakon o srednjoj školi: čl. 3 st. 1 tač. l a person who first
  establishes employment in a secondary school on the tasks of a teacher or a stručni saradnik, čl. 126 st. 1 a person
  who first establishes employment in the occupation for which he was educated (any post), so a saradnik on his first
  job is and is not a pripravnik.
- **Kind**: definition_defect (failure `unsatisfiable`). **Scope**: intra_act. **Severity guess**: low (who may be
  hired as an intern without the professional exam and who serves the nine-month internship; narrow cases).
- **Norms** (act `Zakon o srednjoj školi`, gazette `Službene novine Zeničko-dobojskog kantona 9/17` for all):
  1. čl. 3 st. 1 tač. l: "Pripravnik je lice koje prvi put zasniva radni odnos u srednjoj školi na poslovima i radnim
     zadacima nastavnika ili stručnog saradnika radi stručnog osposobljavanja za samostalan rad."
  2. čl. 126 st. 1: "Pripravnik je lice koje prvi put zasniva radni odnos u zanimanju za koje se obrazovalo radi
     stručnog osposobljavanja za samostalan rad."
  3. čl. 128 st. 1: "Nastavnik, stručni saradnik i saradnik koji prvi put zasniva radni odnos u statusu pripravnika,
     stiče pravo polaganja stručnog ispita po isteku pripravničkog staža koji traje 9 mjeseci."
  4. čl. 114 st. 2: "Na nastavnika, odnosno stručnog saradnika koji se prima u svojstvu pripravnika, ne odnosi se
     traženi uvjet iz stava (1) tačka b) ovog člana."
  5. čl. 3 st. 1 tač. k: "Saradnik je kvalifikovano lice angažovano u obrazovno-odgojnom radu pod stručnim nadzorom
     nastavnika."
  6. čl. 129 st. 2: "Do momenta sticanja uslova za samostalan obrazovno-odgojni rad nastavnik, stručni saradnik i
     saradnik radi uz instrukcije i pod nadzorom mentora."
- **Defect fields (draft)**: term `Pripravnik`; definition_norms [1, 2]; failure `unsatisfiable`; why: both
  definitions are of one term in one scope (čl. 3 st. 1: "Definicije koje se koriste u ovom Zakonu"; čl. 126 has no
  scope words, so the whole act) and they differ on a person the act admits: a saradnik (norm 5) who takes his first
  job ever, in a secondary school, in the occupation he was educated for. By čl. 126 st. 1 he is a pripravnik (first
  employment in his occupation, for training for independent work, which the act gives saradnici too, norms 3 and 6);
  by čl. 3 st. 1 tač. l he is not (the post is neither a teacher's nor a stručni saradnik's). No meaning of the term
  satisfies both. Reading: both read as full definitions ('X je lice koje …', the form of every item of čl. 3 and of
  čl. 126 st. 1 alike); the act itself uses both extensions: čl. 128 st. 1 that of čl. 126 (saradnik 'u statusu
  pripravnika'), čl. 114 st. 2 that of čl. 3 (only teacher and stručni saradnik). Second witness, on the literal
  reading of čl. 3 ('prvi put … u srednjoj školi'): a teacher who has taught for years in a primary school takes his
  first secondary-school post: čl. 3 makes him a pripravnik, čl. 126 does not (not his first employment in the
  occupation).
- **Effect**: whether such a person may be hired without the professional exam (čl. 114 st. 1 tač. b, st. 2), serves
  the nine-month internship and takes the exam after it (čl. 128 st. 1), and works under a mentor (čl. 129).
- **Doubts.** (1) The saving reading of BIH-0420 and BIH-0194 (rejected): one definition read as a sufficient
  condition or description only. Read so (both sufficient, the term their union), the set is satisfiable; on any
  reading where at least one is a full definition a witness exists (the saradnik if čl. 3 is full, the primary teacher
  if čl. 126 is full and čl. 3 read literally). čl. 3 st. 1 is an express definitions article, so the union reading is
  hard to hold for it. (2) The saradnik witness needs a saradnik who works towards independent work; čl. 128 st. 1 and
  čl. 129 st. 2 say the act contemplates it. (3) A saradnik who needs the exam can also train without employment
  (čl. 127), so no duty becomes impossible; the defect is in the term only. (4) The ZDK Zakon o osnovnoj školi has the
  same pair (čl. 3 tač. k 'u osnovnoj školi na poslovima … nastavnika ili stručnog saradnika' and čl. 82 st. 1 word for
  word as secondary čl. 126 st. 1); FBiH Zakon o radu čl. 32 st. 2 defines 'pripravnik' in another act (a control,
  never compared).

## 3. Earlier leads (`mh-175-zdk-education.md`, "Zakon o srednjoj školi (9/17)"), each dispositioned

| Lead | Disposition | Reason |
|---|---|---|
| čl. 20 st. 5 ('iz stava (3)'), čl. 31 st. 3 (points to st. 1, power in st. 2), čl. 25 st. 8 (founder's rights in st. 2–4, which are the Ministry's), čl. 32 st. 5 ('iz stava (1) člana') | mechanical | Wrong or incomplete cross-references; the meant provision is plain (čl. 20 st. 1 consent; čl. 31 st. 2 the founder's power; čl. 25 st. 3–4 the founder's act on closure; čl. 32 st. 1). No norm collides. |
| čl. 56 st. 2 (art school before primary school is finished) vs čl. 3 tač. a, čl. 4 st. 1, čl. 27 tač. a | dropped | St. 2 is an express special rule for the art school ('i prije završetka osnovnog obrazovanja'), and čl. 88 st. 2 lets art-school pupils attend another school too. čl. 3 tač. a / čl. 4 st. 1 describe the school's ordinary pupils, they are not conditions of each enrolment. Against 18/03 čl. 16 (compulsory primary school without interruption) and čl. 17 st. 1: nothing makes the pupil leave primary school; both can be attended. |
| čl. 21 st. 1 vs st. 2 and čl. 22 st. 2 (legal personality of a community); čl. 21 st. 5 vs čl. 22 st. 3 (Ministry consent) | dropped | St. 2 is the special rule for a school for pupils with difficulties organised within a community 'u svojstvu jednog pravnog lica'; čl. 22 st. 2 lets the community itself be a legal person if the schools consent to its statute (as 63/08 čl. 13 st. 3), while each member school keeps its own (st. 1). čl. 22 st. 3 adds a consent to the contract of čl. 21 st. 5; čl. 21 st. 5 does not exclude it: cumulative. |
| čl. 49 st. 2 ('do 15. avgusta tekuće školske godine') | dropped | The school year runs 1 September–31 August (čl. 3 tač. u, čl. 36 st. 1), so 15 August of the current school year is a day that exists before the next year's list; the duty can be met. Which year's textbooks are meant is a reading question, not a defect. |
| čl. 40 st. 1 (no interruption except disasters, epidemics, other especially justified reasons, by the Ministry's decision) vs st. 2–3 (interruption by a work stoppage) | dropped | St. 2–3 regulate the consequences of a strike (a fact governed by the strike law): the fund must be made up; in the final grade the strike may not interrupt teaching if completion is endangered. They give the school no permission to interrupt; st. 1 and the fine of čl. 169 st. 1 tač. d address the school's own decision. Both can be honoured. |
| čl. 107 st. 4 vs st. 3 (a measure in force two months can no longer be softened or lifted) | dropped | St. 4 is the narrower limit on the permission of st. 3 (specialis within one article). The heading 'Prigovor roditelja na ocjenu iz vladanja' does not fit the content: mechanical. |
| čl. 106 st. 3 (no body named for the reprimands of class teacher, class council and director) | dropped | The names of the measures name the body (ukor razrednika, razrednog vijeća, direktora); čl. 150 st. 1 tač. f has the class council 'izriče i drugim organima predlaže' measures; the Ministry's rulebook (st. 4) settles the procedure. Not a gap. |
| čl. 132 st. 1 tač. b ('naučno-nastavne djelatnosti') | mechanical | Copied from a general inspection text; harmless in a secondary-school law. |
| čl. 145 st. 7 ('člana 143. alineja b)') | mechanical | čl. 143 has no items; the director's report is čl. 142 st. 2 tač. z. Not read as a dead rule: the reference is a slip whose target is plain (wrong cross-references are recorded as mechanical, not as findings). |
| čl. 173 st. 2 tač. l (čl. 73 st. (4)) | mechanical | čl. 73 has three paragraphs; the final-exam rulebook is in st. 3. |
| čl. 159 st. 2 ('čl. 141 st. 2 do 9') and st. 3 ('čl. 141 st. 1 i 2', special conditions); headings of čl. 140/141 swapped | mechanical | čl. 141 st. 2–3 are the political-complaints commission and st. 1–2 the candidates' statements; the special conditions are in čl. 140 st. 2. A director of a pupils' home is appointed by the procedure of čl. 141 st. 4–9 and čl. 160; no norm collides. |
| čl. 174 st. 2 ('35 odnosno 25') vs st. 1 (more than 25) | dropped (spent) | The '25' branch cannot meet st. 1's 'više od 25 godina' and is empty, but st. 2 is a list of alternatives ('odnosno'): the '35' branch limits teachers with 25 to 35 years to six years, so the rule is not dead. The six years ran from 15 August 2017 to 15 August 2023. Same drafting as primary čl. 118. |
| čl. 170 st. 2 (responsible person 500–1 000 KM for the lighter offences) vs čl. 169 st. 2 (400–1 000 KM for the heavier) | dropped | Ranges for different offences, not two ranges for one conduct; no fine item of čl. 170 names the conduct of a čl. 169 item. An odd floor (higher for the lighter offence), not a collision. See also section 4 (čl. 169 tač. c / čl. 170 tač. d). |
| čl. 146 st. 4 vs st. 5 (acting director: Ministry consent; private founders freed only from the Government's) | dropped | St. 5 frees a private founder from a consent (the Government's) that st. 1–4 do not require of acting directors; the Ministry's consent of st. 4 can still be obtained. St. 5 (the founder appoints) against st. 2 (the board appoints) is the special rule for private schools. Odd but consistent. |
| čl. 145 st. 6 (no re-appointment after dismissal 'iz st. (1) i (2)'; st. 2 is suspension) | mechanical | St. 2's grounds (breach of law, incompetence, negligence) are grounds of dismissal under st. 1 tač. a, g; the reference reads as the grounds, harmless. |
| čl. 136 st. 4 vs st. 6 (two bases for appointing the same board) | dropped | Cumulative: the Government appoints after a public notice under the FBiH appointments law and the Pravilnik (st. 4), applying its own criteria on the Ministry's proposal (st. 6). One act can meet both. |
| čl. 137 st. 5 ('izvještaj o radu školskog odbora iz stava (2)') | mechanical | St. 2 tač. o is the board's annual report on the school's results; that is meant. |
| čl. 141 st. 3 repeats st. 2's last clause | mechanical | Printed so (meta.json). |
| čl. 114 st. 3 ('Službeni glasnik BiH, broj: 23/4') | mechanical | 23/04. |
| čl. 121 st. 5 ('razlika između primljene plaće koju bi ostvario') | mechanical | Second term missing ('i plaće koju bi ostvario'); the meaning is plain. |

## 4. Considered and dropped

Within the act:
- **'Srednja stručna škola' in two senses** (closest miss as a definition defect): čl. 4 st. 2 tač. d names the
  III-degree school 'srednja stručna škola' (short form 'stručna škola'); čl. 5 st. 2 uses '(u daljem tekstu: srednja
  stručna škola)' for every VET school (technical, art, special-purpose). The two short forms differ ('stručna škola'
  / 'srednja stručna škola'), and each later use of the longer phrase fits čl. 5: čl. 152 st. 1 (every VET school has
  an advisory council, as 63/08 čl. 18 st. 1), čl. 50 st. 3, čl. 72 st. 1. In čl. 111 st. 4 and 6 ('U srednjim stručnim
  školama … 180 ECTS') a technical school would fall under both st. 4/6 and st. 3/5 (240 ECTS): the paragraphs naming
  technical schools are the special rule. Not recorded; the parent may judge otherwise.
- čl. 31 st. 4 (specific contents in religious and private schools above 25 % but not above 35 % 'u odnosu na
  utvrđeni nastavni plan i program', set by the founder, st. 2) vs čl. 32 st. 3 and 63/08 čl. 9 st. 2 (the part
  'koji se izrađuje u školama' at most 30 % of the whole): different parts (founder's specific contents vs the part the
  teachers' council sets, čl. 32 st. 4) and 'u odnosu na' may be a ratio to the plan (35:100 is 26 % of the whole).
  As TK čl. 40 st. 4 (MH-167).
- čl. 169 st. 1 tač. c (teaching by a plan not adopted by the competent body, čl. 35; 1 000–4 000 KM) and čl. 170 st. 1
  tač. d (experimental teaching contrary to čl. 62; 500–2 000 KM): experimental teaching without the Ministry's
  approval falls under both. The ranges overlap (1 000–2 000 KM), so a fine there meets both (BIH-0018 pattern); as a
  permission against a floor, tač. d is the special item (both written the same day). Same for the responsible
  person (400–1 000 / 500–1 000).
- čl. 90 st. 2, čl. 97 st. 4 (one repeat only) vs čl. 97 st. 2–3 ('upućuje se da ponovi razred'): specialis; a pupil
  who has used his repeat loses the right to further regular education (čl. 89 st. 1 tač. c).
- čl. 88 st. 2 ('Izuzetno', art school alongside another school) vs čl. 80 st. 2 (regular status in one school only):
  express exception.
- čl. 116 st. 5, 6, 10 (director hires up to 60 days, instructive teaching, contract for work) vs čl. 116 st. 2 and
  čl. 137 st. 2 tač. a, k (board's competition and selection): express exceptions ('Izuzetno'). čl. 142 st. 2 tač. e
  (director selects 'ostalih radnika') vs čl. 116 st. 2 (board announces the competition): different steps.
- čl. 124 st. 3 (up to five lessons above the norm, 'Izuzetno', counted as overtime) vs čl. 123, FBiH Zakon o radu
  čl. 38 st. 1 (overtime only in listed emergencies, at most eight hours a week): five lessons are under eight hours;
  the ZDK ground is a special rule and ZOR čl. 1 yields to other laws.
- čl. 125 st. 1 (teachers' annual leave 30 working days in the summer break) vs ZOR čl. 47 st. 1 (20 to 30 working
  days): within the range.
- čl. 126 st. 2 (full pay for a first fixed-term job) vs ZOR čl. 32 st. 4–5 (70 %, more by agreement): ZOR allows more;
  special law. čl. 128 st. 1 (nine months) vs ZOR čl. 32 st. 3 (at most a year 'ako zakonom nije drugačije određeno').
- čl. 120 st. 2 (dismissal without notice of an unfit worker sentenced to 'najmanje tri mjeseca') vs ZOR čl. 94
  tač. h (contract ends by law on a sentence 'dužem od tri mjeseca' from the day it is served): at exactly three
  months ZDK requires dismissal, ZOR ends nothing by law: both can be honoured; above three months the dismissal can
  be given on the final judgment, before the contract ends by law, and ZOR čl. 1 yields. The MH-167 three-month hole
  does not occur here (inclusive bound, no 'shorter than' rule).
- čl. 118 st. 3 (a teacher who falls ill with a contagious disease is relieved from teaching until cured) vs st. 5
  (such a person 'ne može raditi u srednjoj školi'): st. 3 does not oblige the school to keep him working; relief
  without other work meets both.
- čl. 137 st. 4 tač. d (director prevented, no assistant: board appoints a teacher meeting the director's conditions,
  with the Ministry's consent) vs čl. 146 st. 3 (board authorises the assistant or a teacher, no consent named):
  cumulative; the board can obtain consent and choose a qualified teacher.
- čl. 145 st. 2, 4 (board suspends) vs st. 3 (school informs the founder, who decides on suspension after an
  indictment): two bodies may both act; no conduct excluded.
- čl. 141 st. 5 (board members from parents and staff must support their councils' proposals) with čl. 138 st. 2
  (majority of all five members): three bound members; if the councils propose different candidates the founder's
  and the local member decide. A contingent split, not an impossible duty.
- čl. 3 st. 1 tač. n vs čl. 149 (tool's same-scope pair 'nastavničko vijeće'): čl. 149 lists tasks, it does not
  redefine membership (čl. 148 st. 1 tač. a matches čl. 3); the director may delegate the chair (čl. 149 st. 2).
  čl. 3 tač. o ('kojim rukovode razrednici') vs čl. 150 st. 2 ('rukovodi razrednik'): who chairs a grade's council
  where it has several classes is left to the school's rules (čl. 148 st. 4); not a definition defect. Circles C1, C2
  (the term mentioned in its own definition): harmless.
- čl. 84 st. 1 (conditional enrolment pending nostrification 'najkasnije do završetka prvog polugodišta tekuće
  godine'): a permission; a pupil who arrives later enrols after nostrification. Not an impossible duty (a permission
  never is) and not a gap.

Against the state framework laws:
- 18/03 čl. 51 st. 3 ('ravnopravne zastupljenosti') vs čl. 136 st. 1 (five members: one founder, one local community,
  one parents, two staff): every group represented, none more than one seat ahead (BIH-0259/0260 rejected). 63/08
  čl. 16 st. 2 (labour market among the pools): pools, not seats (BIH-0353 rejected).
- **18/03 čl. 51 st. 1, 3 vs čl. 158 st. 2–3 (board of a pupils' home: two educators/professional staff, one other
  employee, one local community, one founder; no parents)** (closest miss against 18/03): the collision needs a
  pupils' home to be a 'škola' in the sense of 18/03 čl. 1 ('ustanove koje se … registriraju za pružanje usluga u
  oblasti … srednjeg obrazovanja'). For it: ZDK registers homes in the Registar of institutions meeting the conditions
  for 'djelatnosti srednjeg obrazovanja i odgoja' (čl. 3 tač. c, čl. 19 st. 4), calls their body 'školski odbor' and
  applies the act's management rules to them (čl. 163). Against: 18/03 chapter X is written for teaching schools
  (teachers' council, class council, stručni aktiv, čl. 55, which a home does not have, ZDK čl. 156), and a home's
  activity is accommodation and upbringing (čl. 153), which ZDK čl. 1 lists apart from secondary education. Too
  uncertain to propose.
- 18/03 čl. 51 st. 4 (national structure 'u datom trenutku … u principu prema popisu stanovništva u BiH 1991') vs
  čl. 136 st. 3 ('u pravilu … posljednjim objavljenim popisom'): both soft ('u principu', 'u pravilu'), and 'odražavati'
  with five seats is too imprecise to collide (as MH-167).
- 18/03 čl. 53 st. 3 tač. f (parents' council 'kandiduje i bira') vs čl. 136 st. 1, 4–6 (Government appoints, the
  council proposes and gives majority support): appointment on the council's proposal is a procedure čl. 51 st. 3
  leaves to law (MH-146, MH-167).
- 18/03 čl. 52 st. 1, 63/08 čl. 17 st. 1 (the board appoints the director) vs čl. 140 st. 3–4, čl. 141 st. 4, 6
  (board appoints after the Ministry's opinion with the Government's or founder's consent; without consent the board
  appoints an acting director): the board appoints in every case; consent is procedure (BIH-0553 was certified only
  where the minister appoints himself). čl. 144 st. 2 and čl. 145 (termination, dismissal by the board) are outside
  čl. 52 st. 1.
- 18/03 čl. 17 st. 2 (secondary education in public institutions 'besplatno u skladu sa zakonom') vs čl. 167 st. 1
  tač. e (income 'od upisnine učenika' with the founder's / Government's consent) and čl. 85 st. 2 (foreign nationals
  pay the costs unless a treaty provides otherwise): the state rule defers to law (MH-158 ZP secondary, MH-146);
  BIH-0352 rests on the unconditional čl. 16 st. 5 for compulsory primary education, which does not apply here.
- 18/03 čl. 12 st. 5 and čl. 17 st. 1 (right to compete for any secondary school, access by success) vs čl. 3 st. 1
  tač. d and čl. 80 st. 4 (not older than 18 on the day of enrolment): an age rule for all applicants does not deny
  equal competition (MH-158, MH-167).
- 18/03 čl. 13 st. 2–4 (time recognised 'bez uslovljavanja'; difference subjects by 15 April) vs čl. 83 st. 2
  (dopunski ispit for subjects not studied, on enrolment into grades II–IV) and čl. 104 st. 2, 7: the framework itself
  provides for difference exams (st. 4); ZDK sets no deadline that excludes 15 April (the Ministry's regulation,
  čl. 104 st. 7). Cf. BIH-0354 (rejected).
- 18/03 čl. 7 st. 1 (constituent languages used in all schools) vs čl. 11 st. 6 (a school of one national minority
  teaches wholly in its language, with one constituent language studied): 18/03 čl. 8 and 63/08 čl. 8 st. 6 provide for
  minority-language education; whether studying a language is its 'use' is the TK doubt (BIH-0661), and here the
  minority provisions of both framework laws support the canton.
- 18/03 čl. 19 st. 1–2 (special institutions only for serious difficulties where regular schooling is impossible) vs
  čl. 72 st. 1, čl. 73 st. 1 (special schools for pupils with difficulties in the vocational curriculum, admitted on an
  expert finding 'kojim se određuje način obrazovanja'): the expert finding decides the mode of education and can
  apply the framework's test; 'nemoguće pružiti odgovarajuće obrazovanje' is an open term decided by those experts.
  Not proposed.
- 18/03 čl. 31 st. 1–2, čl. 32, čl. 42–44 vs čl. 14 st. 3–5, čl. 33: copied.
- 63/08 čl. 8 st. 5 (part of the subjects in a world language with approval) vs čl. 11 st. 2: copied (no TK-style
  private-school permission in ZDK). 63/08 čl. 9 st. 2–4, čl. 8 st. 1–4 vs čl. 32: copied (Ministry for minister).
  63/08 čl. 7 st. 4 vs čl. 92 st. 2: a rulebook within the law. 63/08 čl. 5 st. 2 vs čl. 23 st. 2: the three groups
  present. 63/08 čl. 18 vs čl. 152: same rule for every VET school (čl. 5 st. 2 sense). 63/08 čl. 20–21 vs čl. 28,
  čl. 168: copied. 63/08 čl. 13–14 vs čl. 21–22: compatible (registration with the state ministry not excluded).
- Private schools' boards (čl. 136 st. 6: the founder appoints, no composition) vs 18/03 čl. 51 st. 3: silence; the
  founder can meet the framework.

Against the ZDK primary law:
- Primary čl. 72 and čl. 76 are word for word secondary čl. 116 st. 1–9, 11 and čl. 120 (primary adds 'protiv
  imovine'): each governs its own schools; no pair. Primary čl. 102 st. 1 tač. c ('dužem od tri mjeseca', imposed
  sentence) vs secondary čl. 145 st. 1 tač. c ('može izreći … tri mjeseca i više', possible sentence): different laws,
  directors of different schools, different measures. Primary čl. 3 tač. k / čl. 82 st. 1: the same pair as Candidate
  B, for the primary reader.

## 5. Techniques

- **semantic**: every article read and paired against its neighbours, both framework laws, the matching primary
  articles and FBiH Zakon o radu; results in sections 2–4 (Candidate A).
- **finite_case**: closed lists read: school types (čl. 4 st. 2 tač. a–g, čl. 5 st. 2), loss of pupil status (čl. 89
  st. 1), disciplinary measures (čl. 106 st. 2), grounds ending (čl. 144 st. 1) and requiring dismissal (čl. 145 st. 1)
  of the director, ineligibility (čl. 141 st. 12), fine items (čl. 169–171) item by item against the articles they cite
  (one overlap, section 4; čl. 169 st. 1 tač. b cites čl. 19 st. 5, the court register, for the Registar of st. 4/6:
  mechanical). No finite-case candidate.
- **threshold_grid**: provisions with amounts, counts, periods, ages, percentages read. Groups where two or more
  provisions sort the same cases by the same measure:
  (1) **age at enrolment**: čl. 3 st. 1 tač. d 'koji na dan upisa nije stariji od 18 godina' and čl. 80 st. 4 'koji na
  dan upisa nisu stariji od 18 godina': same inclusive bound, consistent.
  (2) **failing grades at the end of the second semester**: čl. 97 st. 1 'jednu ili dvije nedovoljne ocjene' (→ popravni
  ispit) and st. 3 'tri i više nedovoljnih ocjena' (→ repeat), with čl. 96 st. 4 (none → grade completed): contiguous,
  no hole, no overlap.
  (3) **average grade**: čl. 96 st. 2 tač. a–d 'najmanje 4,50' / 'najmanje 3,50' / 'najmanje 2,50' / 'najmanje 2,00'
  (one paragraph; literally overlapping floors, read as the highest band reached, as ZP and TK).
  (4) **share of specific contents**: čl. 31 st. 1 'ne može biti veći od 25%' and st. 4 'Izuzetno … mogu biti i veći od
  25% … ali ne veći od 35%' (religious and private schools): contiguous exception. čl. 32 st. 3 'ne može obuhvatiti više
  od 30%' measures another part on another base (section 4).
  (5) **maximum sentence of the offence**: čl. 136 st. 9, čl. 141 st. 12 tač. b, čl. 145 st. 1 tač. c, čl. 145 st. 3,
  all 'kazna zatvora u trajanju od tri mjeseca i više': same inclusive bound, different consequences; consistent.
  čl. 120 st. 2 'u trajanju od najmanje tri mjeseca' measures the imposed sentence (single provision).
  (6) **acting director's term**: čl. 140 st. 4 'na period od najduže 6 mjeseci', čl. 146 st. 2 'na period koji ne može
  biti duži od šest mjeseci od dana imenovanja', čl. 146 st. 4 'na period najduže od 6 mjeseci': consistent.
  (7) **years of service** (spent): čl. 174 st. 1 'imaju više od 25 godina staža' and st. 2 'manje radnog staža od 35
  odnosno 25 godina': the '25' branch empty, the '35' branch an exception within st. 1; ran out 15 August 2023.
  (8) **teachers' ECTS by school type**: čl. 111 st. 3 / 5 'najmanje četiri godine (240 ECTS bodova)' (technical) and
  st. 4 / 6 'najmanje tri godine (180 ECTS bodova)' (srednje stručne škole): the same cases only if a technical school
  is a 'srednja stručna škola' (čl. 5 st. 2); then the technical-school paragraphs are special (section 4).
  (9) **director's ECTS**: čl. 140 st. 2 tač. c 'najmanje 240 ECTS bodova' (technical and vocational) and tač. d
  'najmanje 300 ECTS bodova' (gymnasiums): a mixed school (čl. 4 st. 2 tač. e) falls under both; 300 meets both.
  (10) **pupils' load**: čl. 37 st. 4 'ne može iznositi više od 35 nastavnih sati sedmično, odnosno 7 nastavnih sati
  dnevno' and čl. 170 st. 1 tač. a 'veći broj sati od broja sati utvrđenih članom 37': contiguous by reference;
  experimental schools may deviate (čl. 47 st. 2).
  Single thresholds (no group): čl. 45 st. 4 (30 pupils), čl. 104 st. 5 ('više od jedne trećine'), čl. 116 st. 5
  (60 days), čl. 124 st. 3 (five lessons), čl. 128 st. 1 (9 months), čl. 130 st. 1 (four years), čl. 143 st. 2–4, čl. 158
  st. 6, čl. 3 tač. v / čl. 36 st. 2–4 (35, 34 + 1, 30 teaching weeks: values per kind of school, consistent). No
  schedule was run.
- **dead_rule**: searched by reading every article; no rule whose own conditions cannot hold together. čl. 174 st. 2
  (alternatives, one branch live) and the references of čl. 145 st. 7 and čl. 159 st. 2–3 (mechanical) were checked.
- **impossible_duty**: the event deadlines read: čl. 19 st. 8, čl. 25 st. 4, čl. 44 st. 3–5, 7, čl. 49 st. 2, čl. 80
  st. 3, čl. 82 st. 1–2, čl. 95 st. 3–5, čl. 97 st. 1, čl. 118 st. 1, čl. 138 st. 4–5, čl. 139 st. 2, 5, čl. 141 st. 8,
  čl. 143 st. 3–4, čl. 146 st. 2, čl. 162 st. 2, čl. 173 st. 1. The act was never amended and its periods count from its
  own entry into force, so the BIH-0556 pattern cannot occur. čl. 44 st. 3–4 (proposal to the Zavod by 15 September,
  adoption with its prior consent by 30 September, no deadline for the consent): contingent on the Zavod, not
  impossible. čl. 118 st. 1 ('Svi radnici … do početka nastave'): read as the workers at that day (later hires prove
  fitness on hiring, čl. 114 st. 1 tač. c, st. 4), so no impossible case. None found.
- **definition_defect**: `definitions.py` (32 definitions; same-scope pairs 'pripravnik' and 'nastavničko vijeće';
  circles C1, C2). 'Pripravnik' is Candidate B; 'nastavničko vijeće' and the circles are harmless (section 4). By hand,
  the tool's misses: čl. 4 st. 1 = čl. 3 tač. a (srednja škola), čl. 153 = čl. 3 tač. b (dom učenika), čl. 148 st. 3 =
  čl. 3 tač. r (razrednik), čl. 36 st. 1 = čl. 3 tač. u (školska godina); 'srednja stručna škola' (čl. 4 st. 2 tač. d,
  čl. 5 st. 2; section 4, not proposed).
- **gap**: express domain, čl. 1 st. 1: "Ovim Zakonom uređuje se obavljanje djelatnosti srednjeg obrazovanja i odgoja,
  osnivanje, organizacija i finansiranje srednje škole, prava i obaveze učenika, roditelja/staratelja, upravljanje i
  rukovođenje u srednjoj školi, rad stručnih organa u srednjoj školi, status nastavnika, stručnih saradnika, saradnika i
  ostalih radnika u srednjoj školi, pedagoško-stručni nadzor i druga pitanja …". Searched: who imposes reprimands
  (čl. 106, 150), who decides a teacher's loss of the right to teach (čl. 122 st. 1 with čl. 137 st. 2 tač. d: the
  board), acting director after six months (a new appointment under čl. 146 st. 2), the board members' mandate length
  (left to the FBiH appointments law and the Pravilnik, čl. 136 st. 4, čl. 138 st. 6: delegation), applicants over 18
  (adult education, čl. 27 tač. b, Zakon o obrazovanju odraslih), late arrivals from abroad (čl. 84). None is a gap.
- **temporal_scope**: one version (9/17, never amended; meta.json amendment check to issue 29/26). In force 15 August
  2017; repealed law 5/04 … 4/14 (čl. 176); old bylaws apply until new ones (čl. 172 st. 2, čl. 173 st. 3). Spent:
  čl. 173 st. 1 (to 15 November 2017), čl. 174 st. 2 (to 15 August 2023); čl. 174 st. 3 counts current mandates.
  Against 18/03 (2003) and 63/08 (2008) posterior does not cross legal orders; Candidate A depends on no date.
- **joint_compliance**: composition rules read: čl. 136 st. 1–3, 7, 8, 11 (five members 1+1+1+2, the founder's member's
  conditions, exclusions) with 18/03 čl. 51 and 63/08 čl. 16; čl. 138 st. 2 with čl. 141 st. 5 (section 4); čl. 141 st. 2
  (commission of five: 2+1+1+1); čl. 158 st. 2–3 (home board 2+1+1+1 = 5); čl. 81 st. 1 (enrolment commission: pedagog
  and two teachers); čl. 23 st. 2 (three groups, no numbers). All can be met together; no tool was run.

## 6. Mechanical, not recorded

- čl. 20 st. 5 'iz stava (3)' (st. 1 meant); čl. 25 st. 8 'iz stavova (2), (3) i (4)' (the Ministry's powers); čl. 31
  st. 3 'iz stava (1)' (st. 2); čl. 32 st. 5 'iz stava (1) člana' (without 'ovog').
- čl. 7 st. 6 'Bosni i i Hercegovini' (LINT-00105).
- čl. 145 st. 6 'stavovima (1) i (2)'; čl. 145 st. 7 'člana 143. alineja b)' (čl. 142 st. 2 tač. z).
- čl. 137 st. 5 'izvještaj o radu školskog odbora iz stava (2)'.
- čl. 159 st. 2–3 (čl. 141 st. 2–9, st. 1–2; the special conditions are čl. 140 st. 2); headings of čl. 140 and 141
  swapped.
- čl. 169 st. 1 tač. b cites čl. 19 st. 5 (court register) for issuing certificates before entry in the Registar
  (čl. 19 st. 4, 6).
- čl. 173 st. 2 tač. l 'čl. 73 st. (4)' (st. 3); tač. a 'Nastavni i planovi'; tač. c lacks 'u skladu'.
- čl. 132 st. 1 tač. b 'naučno-nastavne'; čl. 135 st. 3 'školskom centru' (no school centre elsewhere in the act).
- čl. 141 st. 3 repeats st. 2; čl. 114 st. 3 '23/4'; čl. 121 st. 5 missing term; čl. 112 st. 6 'stave (1)'; čl. 107
  heading.
- čl. 174 st. 2 '35 odnosno 25' (unanchored 35).
- čl. 3 tač. ai and aj printed in one paragraph (as printed).

## 7. Coverage

Every article of the act was read in full (177 of 177). Both framework laws were read in full (61 and 25 articles).
The ZDK primary law and the FBiH Zakon o radu were read only at the meeting articles listed in section 1 (ZOR čl. 94
only its tač. h, from a search hit). Not read: the ZDK Zakon o obrazovanju odraslih (5/14), the FBiH appointments law
(12/03 …) and the state Zakon o zaštiti prava nacionalnih manjina (12/03), to which the act or 63/08 refer; none is
needed for a proposed pair, and none is cited. The Ministry's rulebooks (čl. 172–173) are not in corpus. Ambiguous
provisions, noted where they matter: 'završavaju se polaganjem' (63/08 čl. 11 st. 2, Candidate A), 'prvi put zasniva
radni odnos u srednjoj školi' (čl. 3 st. 1 tač. l, Candidate B), 'srednja stručna škola' (čl. 4 st. 2 tač. d / čl. 5
st. 2), 'u odnosu na utvrđeni nastavni plan i program' (čl. 31 st. 1, 4), whether a pupils' home is a 'škola' of
18/03. Every quote in section 2 was copied from `show.py article` output.

## Parent session's decisions (MH-176)

Reread against the articles. Recorded: Candidate A as **BIH-0700**. Dropped: Candidate B ('pripravnik', čl. 3 st. 1
tač. l / čl. 126 st. 1): the act uses the term for the wider class (čl. 128 st. 1 counts saradnici among interns), so the
narrower item of čl. 3 reads as a sufficient description of the teacher and stručni saradnik interns čl. 114 st. 2 speaks
of; on that union reading, the one that rejected BIH-0420 and BIH-0194, the definitions have a meaning and fix it. The
failing-grade group (čl. 97 st. 1, 3) was searched on a grid, schedule `zdk-ss-97`: no overlap, a gap only at 0 failing
grades, the pupil who has finished the grade (čl. 96 st. 4).
