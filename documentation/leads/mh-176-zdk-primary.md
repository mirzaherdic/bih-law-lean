# MH-176: Zeničko-dobojski kanton, Zakon o osnovnoj školi: reading and leads

Act: `corpus/canton-zenicko-dobojski/zakon-o-osnovnoj-skoli` ("Zakon o osnovnoj školi", Službene novine
Zeničko-dobojskog kantona 3/18; 121 articles; published 2 March 2018, in force on the eighth day, čl. 121; never amended,
meta.json amendment check to issue 29/26). This file is the reader's notes for the parent session. Nothing here is recorded
in `findings/findings.json`.

## 1. Read in full

- **The act, every entry** (čl. 1–121). I read scope and definitions first (čl. 1, 2, 3 tač. a–am, 4, 5), then the penal,
  transitional and final articles (čl. 114–121), then čl. 6–113 in order. I also read `meta.json`: the printing notes
  (the items of čl. 3 run 'ah)', 'aj)'; rejoined lines; hyphens) and the amendment check.
- **State framework law, every article**: Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni
  glasnik BiH 18/03, čl. 1–61). This covers the binding words (čl. 1 st. 16–17, čl. 59 st. 3), catchment areas (čl. 12),
  recognition (čl. 13), starting age (čl. 16), religion (čl. 9), parents (čl. 22–28), private schools (čl. 29–32), the
  common core (čl. 42–45), and the board, director and councils (čl. 50–55). I reread these existing findings: BIH-0258
  (USK, '5 godina i šest mjeseci' in March, certified) and BIH-0658 (TK) in full; the titles and rejected_reason of
  BIH-0259, BIH-0290, BIH-0298, BIH-0551, BIH-0552, BIH-0553 and BIH-0555; the exact-threshold gaps BIH-0449 and BIH-0535;
  the crossed-conditions progression conflict BIH-0554 (ŽP, certified) with BIH-0368 (rejected, lex specialis); and the
  list of every `dead_rule`, `impossible_duty` and `definition_defect` finding, for the shape of cross-reference dead rules
  (BIH-0145, 0431, 0441, 0545) and rejected ones (BIH-0208, 0372, 0532, 0581).
- **Where the acts meet**: I read these articles of the ZDK Zakon o srednjoj školi (9/17): čl. 116 (hiring, the joint
  Kriteriji for primary and secondary schools, 60-day hiring without competition), čl. 117 (technological surplus, the joint
  Okvirni program) and čl. 120 (unfitness, 'najmanje tri mjeseca'). From the FBiH Zakon o radu (Službene novine Federacije
  BiH 26/16, 89/18, 23/20, 44/22, 39/24) I read čl. 1 (deferral to other laws), čl. 47 st. 1 (annual leave 20–30 working
  days), čl. 94 tač. h–i (contract ends on serving more than three months) and čl. 96 st. 1 (dismissal with notice).
- **Tool run**: `python3 scripts/corpus/definitions.py corpus/canton-zenicko-dobojski/zakon-o-osnovnoj-skoli` (33
  definitions, 3 circles, 2 same-scope pairs; see section 5).

## 2. Proposed candidates

### C1. School-starting age: 5 years 6 months by 1 March (ZDK) vs six by 1 April (framework)

Title: *School-starting age: compulsory education begins in the calendar year in which the child turns six by 1 April,
one year earlier only on the parents' initiative or with their consent (Okvirni zakon o osnovnom i srednjem obrazovanju
čl. 16 st. 2, 4) vs Zeničko-dobojski kanton starts compulsory education in the calendar year in which the child turns
5 years and 6 months by 1 March, enrols every 'školski obveznik' in May and fines a parent who does not enrol it (Zakon o
osnovnoj školi čl. 3 st. 1 tač. c, čl. 5 st. 3, čl. 42 st. 1, 5, čl. 116 st. 1)*.

- Kind: `duty_conflict`.
- Scope: `entity_vs_state`.
- Severity: **high**. It affects every child born 2 April–1 September, every year.
- Shape: the same as BIH-0258 (USK, certified, '5 godina i šest mjeseci' in March), BIH-0551, BIH-0289 and BIH-0658.

Norms. I checked every quote with `show.py article`.

1. Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini, Službeni glasnik BiH 18/03, čl. 16 st. 2:
   "Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava šest godina života"
2. same, čl. 16 st. 4: "Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja i uz konsultacije s drugim
   stručnim i nadležnim institucijama, mogu dozvoliti jednu godinu ranijeg ili odgođenog početka obaveznog obrazovanja,
   ukoliko je to u najboljem interesu djeteta."
3. Zakon o osnovnoj školi, Službene novine Zeničko-dobojskog kantona 3/18, čl. 5 st. 3: "Obavezno obrazovanje počinje u
   kalendarskoj godini u kojoj dijete do 1. marta navršava 5 godina i 6 mjeseci života"
4. same, čl. 3 st. 1 tač. c: "Školski obveznik je dijete koje u kalendarskoj godini do 1. marta navršava 5 godina i 6
   mjeseci života"
5. same, čl. 42 st. 1: "Upis u redovnu osnovnu školu obavlja se u mjesecu maju, na osnovu spiska školskih obveznika"
6. same, čl. 42 st. 5: "Za upis školskih obveznika, redovno pohađanje nastave i uredno izvršavanje obaveza učenika prema
   školi odgovorni su roditelji."
7. same, čl. 116 st. 1: "Novčanom kaznom od 100 do 500 KM kaznit će se za prekršaj roditelj, ako ne upiše dijete u
   osnovnu školu"
8. same, čl. 45 st. 1: "Redovna osnovna škola dužna je da obavi upis školskih obveznika sa određenog školskog područja".
   Also čl. 114 st. 1 tač. f, which fines the school if it "ne upiše djecu sa svog školskog područja u predviđenom roku
   (član 42. stav 1.)".
9. The exceptions. čl. 43 st. 3: "Od obaveze upisa u redovnu osnovnu školu može se privremeno osloboditi školski
   obveznik, na osnovu pismenog zahtjeva roditelja i mišljenja školske komisije, ukoliko je to u interesu djeteta". čl. 5
   st. 4: "Roditelj može zatražiti ranije pohađanje osnovne škole samo ako je dijete spremno i pripremljeno za pohađanje
   prvog razreda, pod uslovom da do kraja kalendarske godine navršava šest godina života."
10. The framework's binding words. čl. 1 st. 16: "nadležne obrazovne vlasti) … obavezni su primjenjivati i poštivati
    principe i norme utvrđene ovim zakonom". čl. 59 st. 3: "Svi zakoni u entitetima, kantonima i Brčko Distriktu BiH, kao i
    drugi odgovarajući propisi iz oblasti obrazovanja uskladit će se s odredbama ovog zakona".

Reasoning.

- **Who is bound.** The parents must enrol (čl. 42 st. 5; fine under čl. 116 st. 1; čl. 65 st. 1). The public school must
  enrol the 'školski obveznici' of its area in May (čl. 42 st. 1, čl. 45 st. 1; fine under čl. 114 st. 1 tač. f).
- **How the ZDK rule reads.** It is a cut-off rule ('do 1. marta'), not the narrow 'u martu' that BIH-0258 had to
  consider. Compulsory education begins in the first calendar year by whose 1 March the child is 5 years 6 months old,
  that is, born on or before 1 September six years earlier. The definition of 'školski obveznik' (čl. 3 st. 1 tač. c) uses
  the same words.
- **How the framework reads.** On the cut-off reading certified in BIH-0289, BIH-0551 and BIH-0258, compulsory education
  begins in the first calendar year by whose 1 April the child is six. A start one year earlier is the 'jednu godinu
  ranijeg … početka' of st. 4. It is lawful only on the parents' initiative or with their consent, by the competent
  authorities.
- **Witness.** A child born on 15 May 2020 in Zenica; the parents ask for nothing.
  - Under ZDK: the child is 5 years 6 months on 15 November 2025, so it is a 'školski obveznik' of 2026. Its compulsory
    education begins in 2026 (school year 2026/27), and the parents must enrol it in May 2026.
  - Under the framework: the child is six on 15 May 2026, after 1 April, so its compulsory education begins in 2027.
  - No conduct honours both. Enrolling in 2026 without the parents' initiative or consent is an earlier start the
    framework forbids. Not enrolling breaks čl. 42 st. 5 and is fined under čl. 116 st. 1.
- **The ZDK exceptions.** The temporary release of čl. 43 st. 3 needs the parents' written request, so it removes only
  children whose parents ask; the witness asks nothing. čl. 5 st. 4 concerns an even earlier start, on request.
- **Controls.** A child born in February 2020 is six by 1 April 2026: both laws start it in 2026. A child born on
  15 October 2020 reaches 5 years 6 months on 15 April 2026: both laws start it in 2027. No collision in either.
- **Priority.** Two legal orders. Neither law is the special or the later one with respect to the other, and no clause of
  either act defers to the other.
- **Binding force.** As in BIH-0551 and BIH-0258: the framework binds the cantons by its own words (čl. 1 st. 16, čl. 59
  st. 3). Whether the State may bind cantons in education is left open, as in those findings. The ZDK act does not name the
  Okvirni zakon; its only 'Okvirn…' references are to the Framework Convention (čl. 6 st. 7) and to the Okvirni program
  for technological surplus. But it copies framework čl. 5, 6, 9 st. 1–4, 12 st. 1–4 and 6, 13 st. 1–3, 22–28, 31–32, 41
  st. 2–3, 53 st. 1–3 and 54 nearly word for word (ZDK čl. 5 st. 8, 6 st. 1, 9, 19 st. 3–4, 10, 12, 14, 63 st. 3–5,
  64–66, 11 st. 7, 10–11, 20 st. 5–6, 61). Its čl. 24 st. 3 also ties the curriculum to the common cores of the State
  Agency.

Doubts.

1. čl. 5 st. 5 ('obavezno u trajanju od devet godina za svu djecu od šeste do petnaeste godine života (u daljem tekstu:
   školski obveznici)') may be read as a second definition of 'školski obveznik'. Like USK čl. 21 st. 4 in BIH-0258
   doubt (1), it is a loose statement of the nine-year band and does not fix the year of the start; see section 4.
2. Whether 'do 1. marta' is inclusive moves only the edge day.
3. The Pravilnik o upisu (čl. 43 st. 4) is not in corpus and cannot change the law's words.

### C2. A second- or third-grader with three or more failing grades: promoted (čl. 53 st. 2) vs repeats (čl. 53 st. 5)

Title: *Pupil of the second or third grade who ends the teaching year with three or more failing grades: moves up to the
next grade 'koji … imaju jednu ili više ocjena nedovoljan (1)' (Zakon o osnovnoj školi čl. 53 st. 2) vs 'Učenik koji na
kraju drugog polugodišta ima tri i više nedovoljnih ocjena … upućuje se da ponovi razred' (čl. 53 st. 5)*.

- Kind: `duty_conflict`.
- Scope: `intra_act`.
- Severity: **medium**. It is a real case, but few pupils of grades II–III have three failing grades.
- Shape: the same as BIH-0554 (ŽP, certified: promotion rule and repeat rule with crossed conditions; specialis does not
  decide).

Norms (all Zakon o osnovnoj školi, Službene novine Zeničko-dobojskog kantona 3/18; checked):

1. čl. 53 st. 2: "učenici II i III razreda koji na kraju nastavne godine imaju jednu ili više ocjena nedovoljan (1)
   prevode se u naredni razred."
2. čl. 53 st. 5: "Učenik koji na kraju drugog polugodišta ima tri i više nedovoljnih ocjena i učenik koji ne položi
   popravni ispit upućuje se da ponovi razred."
3. Context. čl. 53 st. 3: "Učenik IV i V razreda koji na kraju drugog polugodišta ima jednu ili dvije ocjene nedovoljan
   (1) prevodi se u naredni razred." čl. 53 st. 4: "Učenik iz stava (2) i (3) ovog člana, koji po treći put stekne uslov
   za prevođenje u naredni razred ponavlja razred koji je posljednji pohađao." čl. 50 st. 2, 4 (numerical grades, with
   'nedovoljan (1)', from grade II on).

Reasoning.

- **Who is bound.** The school, through the class teacher who sets the final grades in class teaching (čl. 51 st. 5).
  The decision for the pupil: move up or repeat.
- **Same moment.** 'Na kraju nastavne godine' (st. 2) and 'na kraju drugog polugodišta' (st. 5) are the same moment. The
  teaching year ends with the second half-year (čl. 30 st. 2, čl. 3 st. 1 tač. u).
- **Witness.** A third-grader in Zenica, enrolled in the third grade for the first time. At the end of the 2025/26
  teaching year the pupil has 'nedovoljan (1)' in Bosnian, mathematics and 'Moja okolina'.
  - st. 2 orders the pupil moved up ('jednu ili više' includes three).
  - st. 5 orders the pupil to repeat ('tri i više').
  - st. 4 does not reach the pupil, who meets the promotion condition for the first time.
- **No express exception.** st. 5 has no grade limit. Contrast TK čl. 61 st. 6 ('Ученик од IV до IX разреда'), the sibling
  rule MH-167 found consistent. Neither paragraph says 'izuzetno' or names the other.
- **The later paragraphs do not settle it.** For grade IX the act removes st. 5 by special rules with an express negation:
  st. 6 ('Učenik devetog razreda … ili ne položi popravni ispit … ne ponavlja razred') and st. 7 ('Učenik devetog razreda
  koji ima više od dvije nedovoljne … ne ponavlja razred'). Each is a strict subset of a limb of st. 5, so lex specialis
  settles those. st. 2 has no such words for grades II–III.
- **Priority.** The conditions cross. A second-grader with one failing grade falls only under st. 2; a seventh-grader with
  three falls only under st. 5. So specialis does not decide (as in BIH-0554, `unsettled_within_act_of_incomparable`). One
  act, one date: no posterior.
- **Controls.** A third-grader with one or two failing grades: st. 2 only. A fourth-grader with three: st. 5 only (st. 3
  covers one or two). A first-grader: descriptive assessment, no 'nedovoljne ocjene' (čl. 50 st. 3), so st. 5 cannot
  apply.

Doubts.

1. A reader may say 'jednu ili više' shows the legislature meant every pupil of grades II–III to move up, with st. 4 as the
   only brake. That is the reconciling reading, but it is not written as an exception.
2. The Pravilnik on assessment (čl. 50 st. 7) and on exams (čl. 49 st. 4, čl. 53 st. 11) are not in corpus. They cannot
   change the law's words.

### C3. Objection to a disciplinary measure: seven days from receipt (čl. 60 st. 3) vs eight days from imposition (čl. 65 st. 5)

Title: *Parent's objection to an educational-disciplinary measure: 'u roku od sedam dana od dana prijema rješenja' (Zakon
o osnovnoj školi čl. 60 st. 3) vs 'u roku od (8) dana, od dana izricanja' (čl. 65 st. 5)*.

- Kind: `permission_conflict`.
- Scope: `intra_act`.
- Severity: **medium**. It affects every objection to a measure, but the collision is a day or a few days at the edge.
- Shape: the example of `conflicts.md` ('Art. 12 gives 8 days to appeal, Art. 40 of the same law gives 15 for the same
  decisions').

Norms (Zakon o osnovnoj školi 3/18; checked):

1. čl. 60 st. 3: "Roditelj učenika ima pravo prigovora na odgojno-disciplinsku mjeru nastavničkom vijeću, a za mjeru ukor
   nastavničkog vijeća i premještaj u drugo odjeljenje iste škole žalba se upućuje školskom odboru, u roku od sedam dana od
   dana prijema rješenja."
2. čl. 65 st. 5: "Roditelj, u interesu svoje djece, ima pravo prigovora na odgojno-disciplinsku mjeru u roku od (8) dana,
   od dana izricanja."
3. Context. čl. 60 st. 2 lists the measures: tač. a–c reprimands, tač. d council reprimand with transfer to another
   class, tač. e transfer to another school. čl. 106 st. 2 tač. r: the teachers' council "razmatra odgojno-disciplinske
   mjere i donosi odgovarajuće odluke". čl. 94 st. 2 tač. j: the board handles "žalbi učenika, odnosno roditelja učenika na
   odluku o izricanju odgojno-disciplinske mjere iz člana 60. ovog zakona".

Reasoning.

- **Who is bound.** The parent, who holds the right, and the teachers' council, which must decide a timely objection and
  reject a late one.
- **Same remedy.** Both paragraphs grant the same remedy ('pravo prigovora na odgojno-disciplinsku mjeru') against the
  same measures. They fix different periods (7 and 8 days) from different events (receipt of the decision, imposition).
- **Witness.** On 1 October a 'ukor razrednika' (čl. 60 st. 2 tač. a) is imposed by a decision handed to the parent the
  same day. The parent lodges an objection with the teachers' council on 9 October, the eighth day.
  - čl. 65 st. 5: the objection is in time; the parent has the right.
  - čl. 60 st. 3: the seven days ended on 8 October; there is no right to object.
- **Mirror witness.** A decision imposed on 1 October and delivered on 5 October: čl. 60 st. 3 runs to 12 October,
  čl. 65 st. 5 ends on 9 October.
- **Priority.** One act, one date, no express clause. Neither paragraph is more special: both cover every measure and every
  parent. čl. 60 sits in the article on measures, čl. 65 in the parents' chapter, and placement is not a priority rule.
  The school rules (čl. 41 st. 3 tač. k, 'utvrđivanje žalbenog postupka') and the Ministry's rulebook (čl. 60 st. 7) cannot
  set a third period against the law.

Doubts.

1. **The reading of čl. 60 st. 3.** The candidate needs 'u roku od sedam dana od dana prijema rješenja' to govern the
   whole sentence (the objection to the council as well as the appeal to the board). The comma before 'u roku' supports
   it. If it governs only the 'žalba' for measure tač. d, then for tač. a–c and e only čl. 65 st. 5 fixes a period and
   there is no collision. For tač. d there would then be a 'žalba' to the board (7 days from receipt) beside a 'prigovor'
   (8 days from imposition). That is a weaker overlap of two remedies with different names.
2. '(8)' printed in brackets looks like a drafting remnant, but the number is unambiguous.

### C4 (low). Teachers 'iz stava (1) i (2)' with less service than st. 1 and 2 require of them (čl. 118 st. 3)

Title: *Transitional right to continue teaching for at most six years granted to 'Nastavnici iz stava (1) i (2) ovog člana
koji imaju manje radnog staža od 35 odnosno 25 godina' (Zakon o osnovnoj školi čl. 118 st. 3), where st. 1 and 2 describe
those teachers by 'stažom od 35 i više godina' and 'više od 25 godina staža': the rule applies to nobody*.

- Kind: `dead_rule`.
- Scope: `intra_act`.
- Severity: **low**. The six years ended on 10 March 2024. Before that, the literal reading denied the right to the very
  teachers it was written for.
- Shape: cross-reference dead rules (BIH-0145, BIH-0431), but by the attributes of the persons referred to.

Norms (Zakon o osnovnoj školi 3/18; checked):

1. čl. 118 st. 3: "Nastavnici iz stava (1) i (2) ovog člana koji imaju manje radnog staža od 35 odnosno 25 godina radnog
   staža, mogu nastaviti rad u toj školi u periodu ne dužem od šest godina, od dana stupanja na snagu ovog zakona."
2. čl. 118 st. 1: "Nastavnici sa završenom učiteljskom školom i stažom od 35 i više godina, a koji su na dan stupanja na
   snagu ovog zakona zatečeni u nastavi u osnovnoj školi, mogu i dalje obavljati poslove na kojima se nalaze"
3. čl. 118 st. 2: "Nastavnici muzičke kulture, likovne kulture i tjelesnog i zdravstvenog odgoja koji su završili
   odgovarajuću srednju školu, položili pedagoško-didaktičko-metodičku grupu predmeta, imaju više od 25 godina staža i imaju
   položen stručni ispit, mogu izvoditi nastavu svog predmeta."

Reasoning.

- **The conditions.** st. 3's conditions are joined by a relative clause ('koji imaju'). Its persons are 'Nastavnici iz
  stava (1) i (2)', that is, teachers with all the attributes st. 1 or st. 2 gives them, service included.
  - st. 1 persons have 'stažom od 35 i više godina'; st. 3 asks for 'manje … od 35'.
  - st. 2 persons have 'više od 25 godina staža'; st. 3 asks for 'manje … od 25'.
  - Both conjunctions are unsatisfiable on the formal conditions alone ('odnosno' pairs 35 with st. 1 and 25 with st. 2).
- **No other source of cases.** No other provision supplies them. čl. 69 st. 2 requires higher education for all teaching
  in grades I–IX. Without st. 3, a teacher with only učiteljska škola or secondary school and less service has no title to
  stay.

Doubts.

1. The intended meaning is plain: teachers with the qualifications of st. 1 and 2 who lack the service. A court would
   read 'iz stava (1) i (2)' as naming the qualification only. The parent must decide whether this is a recordable
   dead_rule on the literal reading or a mechanical slip. The same drafting is in the secondary law čl. 174 st. 2 (MH-175
   lead); that is for its reader.
2. st. 1 says 'staž', st. 3 'radni staž'. Reading the two as different measures (e.g. teaching staž vs total service)
   would revive the rule. Nothing in the act distinguishes them.
3. Spent since 10 March 2024 (in force 10 March 2018, čl. 121; six years).

### C5 (low). The Ministry decides 'o zahtjevima iz prethodnog stava': st. 11 holds no request (čl. 19 st. 12)

Title: *Guidelines and decisions of the Ministry on 'zahtjevima iz prethodnog stava' (Zakon o osnovnoj školi čl. 19
st. 12): the preceding paragraph, st. 11, is the director's transfer approval and contains no request; the parents'
request is in st. 10*.

- Kind: `dead_rule`.
- Scope: `intra_act`.
- Severity: **low**. The Ministry's power to decide the parents' request stands in st. 10 itself.

Norms (Zakon o osnovnoj školi 3/18; checked):

1. čl. 19 st. 12: "Ministarstvo izdaje smjernice za odlučivanje i rješava o zahtjevima iz prethodnog stava imajući u vidu
   da su smjernice u skladu s prinicipima i pravima utvrđenim ovim zakonom."
2. čl. 19 st. 11: "Prelazak će se izvršiti na osnovu pisanog dokumenta koji se naziva odobrenje prelaska, a koji direktor
   škole u kojoj je dijete registrovano šalje direktoru škole u koju učenik prelazi."
3. čl. 19 st. 10: "Na zahtjev roditelja učenika, Ministarstvo može, u iznimnim slučajevima, dijete izuzeti od obaveze
   pohađanja određene škole iz ovog člana"
4. Source of the wording: Okvirni zakon čl. 12 st. 4: "Nadležno ministarstvo može izdati smjernice za odlučivanje po
   zahtjevima iz prethodnog stava". There st. 3, the request, immediately precedes; ZDK inserted st. 11 in between.

Reasoning. The rule's object is a request 'iz prethodnog stava'. st. 11 provides for a document the director sends; it
names no request and nobody who could make one. As in BIH-0431 and BIH-0441 (a reference that, after insertion or
renumbering, names a paragraph with no such object), the rule has no case.

Doubts.

1. A reader may take 'prethodnog stava' to mean the preceding paragraphs (st. 10 included). The act uses 'prethodnog
   stava' only for the paragraph immediately before (e.g. čl. 11 st. 9, čl. 43 st. 2, čl. 53 st. 10, čl. 54 st. 3, čl. 75 st. 8).
2. The guideline limb ('izdaje smjernice za odlučivanje') might be read as standing alone. It is tied to the same object.
3. The practical effect is nil. The MH-175 lead listed it as mechanical; the parent may keep it there.

## 3. Earlier leads (`mh-175-zdk-education.md`, "Zakon o osnovnoj školi (3/18)"), each dispositioned

| Lead | Disposition | Reason |
|---|---|---|
| čl. 19 st. 12 'zahtjevima iz prethodnog stava' → st. 11 | **candidate C5** (low dead_rule) or mechanical | See C5. St. 11 contains no request; st. 10 holds the request and the Ministry's power. |
| čl. 22 st. 9: founder's rights 'iz stavova (2), (3), (4) i (5)'; st. 2 and 4 are Ministry powers | mechanical | The founder does appear in st. 3 (receives the proposal), st. 4 (adopts the closing act, else the Ministry decides) and st. 5 (must let pupils finish). Only st. 2 has no founder's role. The rule has cases, so it is not dead. |
| čl. 19 st. 1 (Government sets the area on the council's proposal) vs st. 8 (Ministry harmonises it with the municipalities) | dropped | The steps are successive: the Ministry harmonises with the municipal authorities, then the Government adopts on the council's proposal. Neither bars the other's conduct. |
| čl. 35 st. 3–4: board adopts by 30 September with the Zavod's prior consent; proposal to the Zavod by 15 September; no deadline for the consent | dropped | Not an impossible_duty. The Zavod can consent in time, so compliance depends on a body's conduct the law leaves open. A duty that is slow or hard is not impossible (defects.md). No collision either. |
| čl. 40 st. 2 'do 15. augusta tekuće školske godine' (the school year ends 31 August, čl. 3 tač. t, čl. 30 st. 1) | dropped (drafting) | The deadline falls near the end of the school year in progress, so the approved books can enter the list for the next year. It can be met and is not a defect kind. The secondary law čl. 49 st. 2 has the same wording. |
| čl. 3 tač. c, čl. 5 st. 3, 5: nine years vs 'do 15. godine' / 'od šeste do petnaeste godine' | dropped (see section 4); the start date is **C1** | 'tako da period … ne može biti kraći od devet godina' subordinates 'do 15. godine', and čl. 53 st. 9–10 keep pupils up to 17. The duration clauses describe the obligation, not who is an obveznik. čl. 5 st. 5 is a loose summary of the nine-year band. |
| čl. 12 st. 5: cantonal co-financing of a private school on a finding by the Assembly 'odnosno gradsko/općinsko vijeće' | dropped | Odd ('odnosno' lets a municipal council's finding open cantonal co-financing), but it is a permission with two possible triggers. Nothing collides, and no defect kind fits. |
| čl. 60 st. 3 (7 days from receipt) vs čl. 65 st. 5 ('(8)' days from imposition) | **candidate C3** | See C3. |
| čl. 52 st. 1, 5, 6: three bases for the general success; st. 4 vs čl. 53 st. 2–3 | dropped | From grade II all grades are numerical (čl. 50 st. 4). For a pupil with no failing grade, the passing grades (st. 1) are all the grades (st. 5). A pupil with a failing grade gets 'nedovoljan (1)' (st. 4) whatever the mean. st. 6 is the aggregate for classes and the school, a different object. st. 4 (general success) and čl. 53 st. 2–3 (promotion) give different outcomes that can both be met: a promoted pupil with 'nedovoljan' general success. |
| čl. 53 st. 2 vs st. 5 | **candidate C2** | See C2. st. 5 vs st. 6 and st. 7 (grade IX) are settled by specialis (strict subsets of a limb of st. 5, with an express 'ne ponavlja razred'). |
| čl. 76 st. 1 vs st. 2 (any final prison sentence makes a worker unfit; dismissal without notice only from three months) | dropped | st. 1 states a status and orders nothing. Below three months the act gives no dismissal, but the FBiH Zakon o radu čl. 96 st. 1 tač. b gives the employer a power to dismiss with notice. A power to decide is an outcome, so there is no gap (as MH-167 decided for TK čl. 87). st. 2 'najmanje tri mjeseca' and ZOR čl. 94 tač. h 'dužem od tri mjeseca' are settled by ZOR čl. 1. Secondary law čl. 120: the same rule for its own workers. |
| čl. 93 st. 9, čl. 98 st. 10 tač. b ('tri mjeseca i više') vs čl. 102 st. 1 tač. c ('dužem od tri mjeseca') | dropped | Different measures. čl. 93 st. 9, 98 st. 10 tač. b and 102 st. 4 measure the penalty that 'može izreći' for the offence (the statutory range). čl. 102 st. 1 tač. c measures the term imposed. A director finally sentenced to exactly three months is not under tač. c. But a final judgment for such an offence means he no longer meets čl. 98 st. 10 tač. b, and čl. 102 st. 1 tač. l ('se u toku mandata utvrdi da ne ispunjava uslove') makes dismissal mandatory. So there is no gap, and the two dismissal grounds do not conflict. |
| čl. 43 st. 4 (enrolment rulebook by the Pedagoški zavod) vs čl. 117 st. 2 tač. k (Ministry to adopt it within six months) | dropped (temporal) / mechanical | čl. 117 st. 2 is a transitional duty that ran out on 10 September 2018, and čl. 117 st. 3 keeps the earlier regulations until adoption. As with TK's three bodies (MH-167), a spent duty and a standing allocation do not collide on any day in a way a defect kind captures. The same pattern: čl. 41 st. 4 (house rules adopted by the school board) vs čl. 117 st. 2 tač. j and čl. 102 st. 1 tač. k ('Pravilnikom o kućnom redu s etičkim kodeksom koji donosi Ministarstvo'). This can also be read as a ministerial model plus each school's own rules. |
| čl. 102 st. 8 → 'člana 99, stav 2, tačka aa)' (the report is tač. z) | mechanical | Not provably dead: tač. aa ('druge poslove utvrđene zakonom, podzakonskim aktima i pravilima škole') can carry a report the school rules require. |
| čl. 115 st. 1 tač. g → čl. 74 st. 2 (data rule in st. 4) | mechanical | The offence's own words ('učini javno dostupnim lične podatke …') are self-contained. Only the citation in brackets is wrong (cf. BIH-0581, rejected). |
| čl. 117 st. 2 tač. n → čl. 53 st. 10 (the rule is st. 11); tač. l → čl. 57 st. 3 (no rulebook there) | mechanical | The duties keep their object: tač. n also cites čl. 49 st. 4, and tač. l also cites čl. 47 st. 3 and čl. 63 st. 6. |
| čl. 117 st. 2 tač. ab, čl. 93 st. 4, čl. 95 st. 1, 7: the board rulebook under three titles | mechanical | 'o formiranju i radu školskog odbora' / 'o radu školskog odbora osnovne škole' / 'o formiranju i radu školskih odbora osnovne škole'. One Ministry rulebook (čl. 95 st. 7). |
| čl. 118 st. 3: teachers 'iz stava (1) i (2)' with less than 35 / 25 years | **candidate C4** (low dead_rule) | See C4. |
| čl. 94 st. 5: 'izvještaj o radu školskog odbora iz stava (2)' (st. 2 tač. n is the school's report) | mechanical | One limb of a disjunctive condition. The other limbs (not acting on orders, acting against acts of the court, Ministry or inspection) are live, so this is not a dead rule. |
| čl. 64 st. 9, čl. 65 st. 2: parents liable for a misdemeanour; no fine? | dropped | The fines exist: čl. 116 st. 4 (not taking the child to observation, 'član 64. stav 9') and čl. 116 st. 1 ('ako dijete ne pohađa nastavu', with čl. 116 st. 2 repeating). |
| čl. 87 st. 1: a teacher 'may lose' the right to teach on a finding of three bodies; no deciding body | dropped | The board decides: čl. 94 st. 2 tač. d ('odlučivanje o prestanku prava nastavnika … na dalji odgojno-obrazovni rad'). čl. 87 st. 2–3 give the consequences. |

## 4. Considered and dropped

- **'Školski obveznik' defined twice** (čl. 3 st. 1 tač. c: the 5-years-6-months-by-1-March rule; čl. 5 st. 5 'svu djecu
  od šeste do petnaeste godine života (u daljem tekstu: školski obveznici)'):
  - Read as two full definitions, they disagree at the edges. A child born in August is an obveznik in May at 5 years
    9 months by tač. c but not by a cardinal reading of st. 5. A child born in September–December is six a year before
    tač. c starts it. On the ordinal reading ('šesta godina života' = age 5–6) the disagreement moves but stays.
  - Dropped: st. 5 states the nine-year band loosely ('od šeste do petnaeste', nine years). The operative start is st. 3
    and tač. c, and the enrolment provisions (čl. 42 st. 1, čl. 45 st. 1) work from the municipal list built on them.
    BIH-0258 read USK's 'od šest do 15 godina života' the same way.
  - The parent may weigh a `definition_defect` (rejected precedents BIH-0194, 0419, 0420 read such a paragraph as a
    description).
- **'Pripravnik' defined twice** (čl. 3 st. 1 tač. k: first employment 'na poslovima i radnim zadacima nastavnika ili
  stručnog saradnika'; čl. 82 st. 1: first employment 'u zanimanju za koje se obrazovalo'; a definitions.py same-scope
  pair):
  - The definitions differ for 'saradnik' and other staff.
  - The only provision that turns on it is čl. 84 st. 1 ('Nastavnik, stručni saradnik i saradnik koji prvi put zasniva
    radni odnos u statusu pripravnika'), whose 'saradnik' limb tač. k would exclude. čl. 82 st. 2 (pay) does not use the
    term, and čl. 68 st. 2 concerns teachers and stručni saradnici, who are in both definitions.
  - Thin practical effect. Not proposed; the parent may weigh a low `definition_defect`.
- **Who appoints the director of a private school** (čl. 98 st. 5: 'Direktora osnovne škole čiji osnivač nije Skupština
  Kantona imenuje školski odbor na osnovu javnog konkursa i uz saglasnost osnivača'; čl. 103 st. 5: 'Osnivač osnovne škole
  u privatnoj svojini imenuje direktora škole bez saglasnosti Vlade Kantona'):
  - Read literally, the two give two appointing bodies.
  - Settled by specialis. Schools in private ownership are a subset of schools not founded by the Assembly: čl. 11 st. 1
    lets any legal or natural person found a school 'u svim oblicima svojine', and čl. 11 st. 9, 14 st. 2 and 22 st. 9 treat
    the Assembly as one founder among others.
  - Not against the framework: čl. 52 st. 1 covers 'Direktora javne škole' only.
- **Acting director and Government consent** (čl. 98 st. 10 tač. d: no 'vršioca dužnosti direktora' who 'nije dobio
  saglasnost Vlade Kantona'; čl. 97 st. 4, 103 st. 2, 4: the board appoints an acting director, with the Ministry's
  consent): the board can appoint someone other than the refused candidate, and tač. d reads naturally as the refused
  candidate. There is no duty no conduct meets.
- **Deferral of school start** (čl. 43 st. 3: temporary release 'na osnovu pismenog zahtjeva roditelja i mišljenja školske
  komisije') vs framework čl. 16 st. 4:
  - The parents' initiative is required, so unlike BIH-0290 and BIH-0552 nothing happens without the parents.
  - The deciding body is unnamed, and the framework's 'jednu godinu' has no ZDK counterpart ('privremeno').
  - No determinate collision; not proposed.
- **Religious education** (čl. 9 st. 2 'u skladu s njegovim ubjeđenjem **i** ubjeđenjem njegovih roditelja' vs framework
  čl. 9 st. 2 '… **ili** ubjeđenjima njihovih roditelja'):
  - Both are 'samo ako' conditions limiting attendance. ZDK's is stricter, so complying with ZDK complies with the
    framework; the framework grants no right to attend.
  - No lock-in like BIH-0555.
- **Catchment area** (čl. 19 st. 3 'odnosno u školu koja je geografski najbliža'; st. 7, institution children) vs
  framework čl. 12 st. 1:
  - st. 8 draws the areas so that each child's area school is its nearest school, so the alternative coincides with the
    area school.
  - st. 10 copies framework čl. 12 st. 3 with its 'i', so there is no BIH-0298 or BIH-0659 analogue.
- **Board composition** (čl. 93 st. 1: five members, one each from the founder, the local community and the parents, two
  from the school) vs framework čl. 51 st. 3: compatible on MH-489's reading (BIH-0259, rejected, the same 1/1/1/2 split).
  čl. 93 st. 3 ('u pravilu', last census) vs framework čl. 51 st. 4 ('u principu … 1991', 'u datom trenutku'): open
  measure, unsupported.
- **Parents' representative on the board**: the parents' council proposes (čl. 93 st. 1, 5) and the Government appoints
  after a public call (st. 4, 6), vs framework čl. 53 st. 3 tač. f ('kandiduje i bira'). This is a procedure the framework
  leaves to law (čl. 51 st. 3), as MH-146 and MH-167 dropped it.
- **Director appointment** (čl. 97 st. 3–4, 98 st. 3, 103 st. 2–4, 101 st. 2): the board appoints and dismisses in every
  case. The Government's or Ministry's consent conditions the appointment but does not take it over. Contrast BIH-0553.
  This meets framework čl. 52 st. 1.
- **Transport at exactly 5 km** (čl. 12 st. 3 'na udaljenosti većoj od 5 (pet) kilometara'; st. 4 'Izuzetno … na
  udaljenosti manjoj od 5 (pet) kilometara … Vlada Kantona … može odobriti dodatni prijevoz'):
  - A pupil living exactly 5 km away is under neither paragraph: no duty to finance and no power to approve.
  - Not proposed as a gap. The absence of a duty to finance is itself an outcome (no transport is owed), unlike BIH-0449
    and BIH-0535, where the person's status or duration must be something. And 'Izuzetno … manjoj' can be read a fortiori.
  - Grid-eligible (section 5); the parent may schedule it.
- **Absence in the second half-year** (čl. 49 st. 1 'nije duži od polovine' / st. 2 'duži od polovine'): complementary
  bounds, no hole. st. 2's first limb ('nije u cjelosti pohađao') overlaps st. 1, but both are permissions ('može') that can
  both be used.
- **Interruptions** (čl. 33 st. 1: no interruption 'izuzev po odluci Ministarstva'; st. 2–3: strikes): st. 2 regulates the
  consequence of an interruption, not a permission to interrupt. čl. 114 st. 1 tač. d fines interruption without a
  decision. No collision.
- **Weekly and daily caps** (čl. 31 st. 5; fine čl. 115 st. 1 tač. a) vs the experimental school (čl. 38 st. 2): an
  express permitted departure, specialis. Unlike TK (MH-167 C5), there is no make-up exception that the fine's words might
  catch.
- **Extension of teaching** (čl. 34 st. 2; fine čl. 115 st. 1 tač. b): no 90 % permission in this act, so no BIH-0124 or
  MH-167 C4 analogue.
- **Secondary law where it meets**: hiring (čl. 72 / secondary čl. 116), technological surplus (čl. 73 / čl. 117) and
  unfitness (čl. 76 / čl. 120) are the same rules, each governing its own schools. The Kriteriji and the Okvirni program are
  single Ministry acts for both. Nothing governs one hiring twice.
- **Labour-law pairs**: teachers' 30 working days of leave (čl. 80 st. 1) are within ZOR čl. 47 st. 1. čl. 76 st. 2 vs ZOR
  čl. 94 tač. h is settled by ZOR čl. 1. The director's rights (čl. 98 st. 9, 100 st. 7) defer to the labour law.

## 5. Techniques

- **semantic**: every article read against the others, against the whole framework law, and against the secondary law
  and Zakon o radu where they meet. Proposed C1 (entity_vs_state), C2 and C3 (intra_act).
- **finite_case**: čl. 53 st. 1–7, grade (I, II–III, IV–V, VI–VIII, IX) × number of failing grades (0, 1–2, ≥3) ×
  correction exam (passed or failed / not sat), enumerated by hand.
  - One cell has two outcomes: II–III with ≥3 failing grades (C2).
  - The IX cells are covered by st. 6–7 as specialis.
  - No cell is empty. Pupils of grades VI–VIII who pass the exam move up by implication.
  - Also čl. 60 st. 2–3 (measure × remedy: prigovor to the council, žalba to the board for tač. d), which leads to C3.
- **threshold_grid**: provisions with amounts, counts, periods, ages and dates:
  - ages and dates: čl. 3 tač. c, čl. 5 st. 3–5 (5 y 6 m by 1 March; six by the end of the calendar year; six to fifteen;
    nine years), čl. 44 (nine years), čl. 53 st. 9–10 (15, 17, 21);
  - distances and percentages: čl. 12 st. 3–4 (5 km), čl. 28 st. 3 (20 %);
  - school calendar and lesson counts: čl. 30 st. 2–3 (37/35, 36/34 weeks), čl. 31 st. 3, 5 (45/40 minutes; 6/26 and
    7/32 lessons), čl. 32 st. 1, 5 (three weeks, one week, one extra week);
  - other counts: čl. 36 st. 4 (30 pupils), čl. 49 (half the teaching time), čl. 52 st. 2 (means), čl. 53 (counts of
    failing grades);
  - deadlines: čl. 54 (3/3/2 days), čl. 60 st. 3 / čl. 65 st. 5 (7/8 days), čl. 72 st. 5 (60 days), čl. 95–97, 100,
    103 (terms, six months, 30 and 60 days);
  - service, prison terms and money: čl. 76 st. 2 (three months), čl. 79 st. 3 (five lessons), čl. 84 st. 1 (nine
    months), čl. 93 st. 9, 98 st. 10, 102 (three months), čl. 114–116 (fines), čl. 118 (35/25 years, six years).

  **Grid-eligible groups** (two or more provisions sorting the same cases by the same measure):
  - (a) **Start age (C1)**. ZDK čl. 5 st. 3 / čl. 3 st. 1 tač. c 'u kalendarskoj godini … do 1. marta navršava 5 godina i
    6 mjeseci života' against framework čl. 16 st. 2 'u kalendarskoj godini u kojoj dijete do 1. aprila navršava šest
    godina života'. The measure is the date of birth against a constant cut-off in the year of start (ZDK: born on or
    before 1 September six years earlier; framework: on or before 1 April). ZDK čl. 5 st. 4 'do kraja kalendarske godine
    navršava šest godina života' is the earlier-start band (on request).
  - (b) **Failing grades (C2)**. čl. 53 st. 1 'jednu ili dvije nedovoljne ocjene' (VI–VIII, IX), st. 2 'jednu ili više
    ocjena nedovoljan (1)' (II–III), st. 3 'jednu ili dvije ocjene nedovoljan (1)' (IV–V), st. 5 'tri i više nedovoljnih
    ocjena' (any grade), st. 6 'jednu ili dvije nedovoljne zaključne brojčane ocjene' (IX), st. 7 'više od dvije nedovoljne
    zaključne brojčane ocjene' (IX). The measure is the number of failing grades at the end of the second half-year,
    with the grade as a category. Overlap at II–III × ≥3.
  - (c) **Objection deadline (C3)**. čl. 60 st. 3 'u roku od sedam dana od dana prijema rješenja' / čl. 65 st. 5 'u roku
    od (8) dana, od dana izricanja'. The measure is days to the objection. The start events differ (receipt vs
    imposition), so a grid needs both as inputs or the same-day case.
  - (d) **Transport**. čl. 12 st. 3 'na udaljenosti većoj od 5 (pet) kilometara' / st. 4 'na udaljenosti manjoj od 5
    (pet) kilometara'. The measure is the one-way distance from the catchment-area school. Hole at exactly 5 km (section 4,
    not proposed).
  - (e) **Absence**. čl. 49 st. 1 'nije duži od polovine ukupnog nastavnog vremena u drugom polugodištu' / st. 2 'duži od
    polovine'. Complementary, nothing to find.
  - (f) **General success**. čl. 52 st. 2 tač. a–d 'najmanje 4,50' / 'najmanje 3,50' / 'najmanje 2,50' / 'najmanje 2,00'.
    Lower bounds only, so the bands overlap. Read as an ordered list (highest band reached), as MH-167 (b) dropped TK's
    list; no two outcomes are asked of anyone.
  - Not a group: the 'three months' provisions. čl. 76 st. 2 'najmanje tri mjeseca' (teacher, term imposed) and čl. 102
    st. 1 tač. c, d 'dužem od tri mjeseca' (director, term imposed) concern different persons. čl. 93 st. 9, 98 st. 10
    tač. b and 102 st. 4 'tri mjeseca i više' measure the statutory penalty, not the term. čl. 31 st. 5 (grade bands, a
    partition) and the fine ranges (different addressees, not thresholds) are not groups either.
- **dead_rule**: I read the conjunctions and cross-references in every article. Found C4 (čl. 118 st. 3) and C5 (čl. 19
  st. 12). Dead limbs of disjunctions or lists that are not dead rules: čl. 22 st. 9 (st. 2), čl. 94 st. 5 ('izvještaj …
  iz stava (2)'), čl. 96 st. 6 ('razrješenja … iz stava (1)', st. 1 is expiry), čl. 102 st. 7 ('stavu (2)', a suspension),
  čl. 102 st. 8 (tač. aa can carry a report), čl. 115 st. 1 tač. g, čl. 117 st. 2 tač. l and n. čl. 44 and čl. 53 st. 4,
  9–10 can hold.
- **impossible_duty**: every period counts from this law's own entry into force (čl. 117 st. 1–2: three and six months
  from 10 March 2018) or from an event; the act was never amended, so there is no BIH-0409/0556 pattern. Event deadlines
  read (all meetable): čl. 22 st. 4, 6, čl. 35 st. 3–5, 7, čl. 40 st. 2–3, čl. 42 st. 1–4, čl. 45 st. 1–3, čl. 46 st. 1,
  čl. 54 st. 2–4, čl. 72 st. 5, 7, čl. 95 st. 5–6, čl. 96 st. 2, 5, čl. 97 st. 3–4, čl. 100 st. 3–4, čl. 103 st. 2, 4.
  čl. 35 st. 3 depends on the Zavod's consent (section 3). čl. 45 st. 3 (parallel school report by 31 August, enrolment
  until the end of August) can be met on the last day.
- **definition_defect**: `python3 scripts/corpus/definitions.py corpus/canton-zenicko-dobojski/zakon-o-osnovnoj-skoli`
  found 33 definitions and 11 aliases. Its questions:
  - Circle C1 (D024 'Pedagoško-stručni nadzor' ↔ D033 'Nadzor', `multiple_meanings?`): harmless. Nadzor is the genus
    listing three kinds, and pedagoško-stručni nadzor is one of them.
  - C2 and C3 (D011, D013 naming themselves): harmless self-mentions ('nastavničkim vijećem rukovodi direktor').
  - Same-scope pair 'osnovna škola' (čl. 3 tač. a, čl. 4 st. 1): the same words, harmless.
  - Same-scope pair 'pripravnik' (čl. 3 tač. k, čl. 82 st. 1): differ, thin effect, not proposed (section 4).
  - 'Školski obveznik' (čl. 3 tač. c, čl. 5 st. 5 alias, not paired by the tool): read and dropped (section 4).
- **gap**: express domain, čl. 1: "Zakonom o osnovnoj školi (u daljem tekstu: Zakon), uređuje se obavljanje djelatnosti
  osnovnog odgoja i obrazovanja, osnivanje i rad osnovne škole, organizacija i finansiranje osnovne škole, prava i obaveze
  učenika i njihovih roditelja-staratelja-usvojitelja, upravljanje i rukovođenje u osnovnoj školi, rad stručnih organa
  škole, rad nastavnika, stručnih saradnika, saradnika i drugih radnika u školi, status nastavnika i drugih radnika škole
  …". Searched and none claimed:
  - unfit workers below three months (ZOR čl. 96 st. 1 tač. b power);
  - the director sentenced to exactly three months (čl. 102 st. 1 tač. l with čl. 98 st. 10 tač. b);
  - transport at exactly 5 km (absence of a duty is an outcome);
  - grade progression (no empty cell);
  - deciding body for loss of the right to teach (čl. 94 st. 2 tač. d).
- **temporal_scope**: one version (3/18, never amended); all provisions govern together from 10 March 2018. čl. 120 repeals
  the 2004 law (5/04, 20/07, 9/11, 4/14). The transitional duties of čl. 117 st. 1–2 ended in June and September 2018, with
  čl. 117 st. 3 keeping the old regulations meanwhile. čl. 118 st. 3 (six years) ended on 10 March 2024 (relevant to C4).
  čl. 118 st. 4 counts current directors' terms. Framework law 18/03 is earlier and of another legal order, so no
  posterior rule applies.
- **joint_compliance**: board composition (čl. 93 st. 1–3, 7, 8, 11): five members in fixed slots, counts consistent.
  st. 3 (ethnic composition 'u pravilu') is soft and unsupported. Against framework čl. 51 st. 3–4 as in section 4. The
  political-activity commission (čl. 98 st. 2: 2 + 1 + 1 + 1 = 5) and the enrolment commission (čl. 43 st. 1: pedagogue or
  psychologist and two class teachers) are consistent. Nothing to report.

## 6. Mechanical, not recorded

- čl. 22 st. 9 → st. (2) (a Ministry power, no founder's right).
- čl. 94 st. 5 'izvještaj o radu školskog odbora iz stava (2)' (st. 2 tač. n is the school's annual report).
- čl. 96 st. 6 'razrješenja … iz stava (1)' (st. 1 is expiry of the term); čl. 102 st. 7 'iz razloga navedenih u … stavu
  (2)' (st. 2 is suspension).
- čl. 102 st. 8 → 'člana 99, stav 2, tačka aa)' (report in tač. z).
- čl. 115 st. 1 tač. g → 'član 74. stav 2' (data rule in st. 4).
- čl. 117 st. 2 tač. l → čl. 57 st. 3 (no rulebook); tač. n → čl. 53 st. 10 (st. 11); tač. a, j 'Pravilnikom' (instrumental
  case inside a list of nominatives).
- The board rulebook under three titles (čl. 93 st. 4, 95 st. 1, 7, 117 st. 2 tač. ab). The Okvirni program under two
  titles: 'u osnovnim i srednjim školama' in čl. 72 st. 2, 'u osnovnim školama' in čl. 73 st. 2 and čl. 117 st. 2 tač. s,
  'u školama' in čl. 72 st. 8. čl. 36 st. 7 'Pravilnikom o radu vijeća' (no adopting body named). čl. 77 st. 6 'Pravilnikom
  o radu škole' vs čl. 78 st. 1 'Pravilnikom o radu osnovne škole'.
- čl. 19 st. 12 (C5, if the parent does not keep it as a dead_rule).
- Printing slips: 'prinicipima' (čl. 19 st. 12), 'prekšaj' (čl. 115 st. 3), 'disciplenskog' (čl. 77 st. 2, as printed),
  'razješenja' (čl. 102 st. 5), '(8)' (čl. 65 st. 5), 'saradnici i radnici' / 'zaposlenika' / 'radnika' used
  interchangeably; čl. 3 items 'ah)', 'aj)' (no 'ai)', meta.json).

## 7. Coverage

Every entry of the act was read in full: 121 articles, čl. 1–121, none empty. The whole state framework law (čl. 1–61) was
read. The secondary law was read where it meets this act (čl. 116, 117, 120), and FBiH Zakon o radu čl. 1, 47, 94, 96.

Not readable in corpus:
- the ZDK Zakon o obrazovanju odraslih (čl. 19 st. 13, čl. 53 st. 6–7);
- the Zakon o ustanovama (čl. 23, 111);
- the Pedagoški standardi i normativi (čl. 12);
- the Ministry's and Zavod's rulebooks listed in čl. 117 st. 2 (enrolment, assessment, exams, disciplinary measures, board,
  director);
- the collective agreement (čl. 82 st. 2, 98 st. 9);
- the criminal codes (for the statutory ranges of čl. 93 st. 9, 98 st. 10, 102 st. 4).

Ambiguous provisions:
- čl. 60 st. 3 (whether the seven days govern the objection to the council or only the appeal to the board; C3 rests on
  the first);
- čl. 5 st. 5 ('od šeste do petnaeste godine života', cardinal or ordinal; C1 doubt 1);
- čl. 118 st. 3 ('iz stava (1) i (2)' with or without the service attribute; C4);
- čl. 103 st. 5 against čl. 98 st. 5 (settled by specialis on the reading that private schools are a subset of schools not
  founded by the Assembly).

## Parent session's decisions (MH-176)

Reread against the articles. Recorded: C1 as **BIH-0697**, C2 as **BIH-0698** (also found on the grid: schedule
`zdk-os-53`, `genuine_c53_2_c53_5`; st. 5 × st. 7 at grade IX settled, `settled_c53_5_c53_7`), C3 as **BIH-0699**.
Dropped: C4 (čl. 118 st. 3 is empty only if 'odnosno' pairs 35 with st. 1 and 25 with st. 2; read as alternatives, as the
secondary twin čl. 174 st. 2 has to be read, a teacher of st. 2 with 26 to 34 years meets it; spent since 10 March 2024);
C5 (čl. 19 st. 12 'zahtjevima iz prethodnog stava' is a wrong reference, a mechanical error, which the method keeps out of
findings; the Ministry's power to decide the request stands in st. 10). The 'pripravnik' pair (čl. 3 tač. k / čl. 82
st. 1) stays dropped, as its secondary twin (see `mh-176-zdk-secondary.md`). The transport group (čl. 12 st. 3–4) was not
put on a grid: kilometres are no counted unit of `run.py`.
