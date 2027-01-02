# MH-212: Zapadnohercegovački kanton, Zakon o odgoju i obrazovanju u osnovnoj školi: reading and leads

Act: `corpus/canton-zapadnohercegovacki/zakon-o-odgoju-i-obrazovanju-u-osnovnoj-skoli` ("Zakon o odgoju i obrazovanju u
osnovnoj školi", Narodne novine Županije Zapadnohercegovačke 20/17, with the Zakon o izmjenama i dopunama 11/24 applied by
`scripts/corpus/amend.py`; not an official consolidation; 110 entries, čl. 1–107 with čl. 65a, 79a and 95a; 688 norms).
Published 16 November 2017 (masthead, meta.json). In force on the eighth day after publication (čl. 107), so 24 November
2017. The amending law 11/24 has been in force since 5 June 2024 (`corpus/conventions/education.md`, MH-211). These are the
reader's notes for the parent session. Nothing here is recorded in `findings/findings.json`, and no screening record or
schedule was written.

## 1. Read in full

- **The method**: `docs/method.md`; `docs/method/candidates.md`, `conflicts.md`, `findings.md`, `defects.md` and
  `temporal.md`; the first part of `docs/method/discovery.md`, for the schedule shapes; `corpus/conventions/education.md`,
  in particular the MH-211 paragraph on this canton's laws.
- **Earlier readers' notes**: `documentation/leads/mh-211-zzh-education.md` (its section on this act is dispositioned in
  section 3); `mh-176-zdk-primary.md` (the model, with the parent's decisions); `mh-158-zp-primary.md`; and the C3 and
  dropped items of `mh-185-bpk-primary.md` (the disciplinary-transfer shape, BIH-0728). I also read the acting-director
  lines of `mh-176-zdk-secondary.md`, `mh-158-zp-primary.md`, `mh-144-education.md` and `mh-185-bpk-primary.md`.
- **The act, every entry.** I read the scope and general articles first (čl. 1–4), then the penal, transitional and final
  articles (čl. 101–107), then čl. 5–100 in order, čl. 65a, 79a and 95a included. I read `meta.json`: the printing notes,
  the term replacements of 11/24 čl. 1, the renumbering in čl. 77, and the fact that 11/24 čl. 20–24 (its own transitional
  and final articles) were not applied and are not in corpus. To see which words 11/24 changed, I read the edit list
  `scripts/corpus/amendments/canton-zapadnohercegovacki-zakon-o-odgoju-i-obrazovanju-u-osnovnoj-skoli.json` (as
  MH-158 did). It shows, for example, that čl. 93 st. 2 already said 'koji raspisuje Ministarstvo' in 20/17, that the budget
  condition of čl. 6 st. 4 dates from 20/17 (11/24 only added 'ili Ministarstvo'), and that 11/24 replaced čl. 23 and čl. 32
  st. 1 whole. Every quote below comes from `show.py` output of the corpus text, not from the edit list.
- **State framework law, every article**: Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini, Službeni
  glasnik BiH 18/03, čl. 1–61. This covers the binding clauses (čl. 1 st. 16–17, čl. 59 st. 3), equal access (čl. 4–5),
  religion (čl. 9), catchment areas (čl. 12), recognition (čl. 13), starting age and free schooling (čl. 16, 18), special
  needs (čl. 19), parents (čl. 22–28), public and private schools (čl. 29–32), autonomy (čl. 41), the common core (čl.
  42–45), the board, director and councils (čl. 50–55), supervision and protection of rights (čl. 56–58), and the final
  articles (čl. 59–61).
- **Existing findings read** (titles, kind, scope, status; explanations where shown):
  - BIH-0258, BIH-0289, BIH-0551, BIH-0658, BIH-0697 and BIH-0726 (starting age);
  - BIH-0290 and BIH-0552 (deferral);
  - BIH-0292 and BIH-0553 (who appoints the director; BIH-0553's explanation in full);
  - BIH-0298, whose explanation I read in full, and BIH-0659 (catchment area);
  - BIH-0555, explanation in full (religious education);
  - BIH-0554 and BIH-0698 (progression);
  - BIH-0728 (disciplinary transfer);
  - BIH-0259's rejected_reason in full (MH-489's reading of 'ravnopravna zastupljenost'), and the titles of BIH-0260,
    BIH-0296, BIH-0297, BIH-0343 and BIH-0351;
  - BIH-0697 to BIH-0708, for scope labels (canton against the framework law is `entity_vs_state`, within one act
    `intra_act`).
  
  No finding cites a ŽZH act yet; the jurisdiction labels in use are 'canton:<Name>', so presumably
  'canton:Zapadnohercegovački'.
- **Where the act meets the ŽZH secondary law** (`zakon-o-odgoju-i-obrazovanju-u-srednjoj-skoli`), I read čl. 52
  (enrolment after primary school, age 17/18), čl. 87 (the same register of unassigned staff of primary and secondary
  schools, word for word as primary čl. 78) and čl. 88 (read then as moves inside one school; that text is čl. 88a, 13/24, MH-3499). I also read its table of
  contents.
- **FBiH Zakon o radu** (Službene novine Federacije BiH 26/16, 89/18, 23/20, 44/22, 39/24), cited by the act as 'općim
  propisima o radu' and 'važećim zakonom o radu' (čl. 75 st. 1, čl. 77 st. 8, čl. 78 st. 5). I read čl. 1 (other laws
  prevail), čl. 22 (fixed term at most three years), čl. 32–34 (trainees, the professional exam, training without
  employment, which counts toward the internship), čl. 35, čl. 94 (termination grounds, prison 'dužem od tri mjeseca'),
  čl. 96 and čl. 97.
- **FBiH Zakon o upravnom postupku**, which the act applies to the school's public-authority decisions (čl. 2 st. 2). I read
  čl. 1, čl. 2 and čl. 227 st. 1–2 (appeal 'u roku od 15 dana, ako zakonom nije drugačije određeno', from delivery).
- **Tool runs**:
  - `python3 scripts/corpus/definitions.py corpus/canton-zapadnohercegovacki/zakon-o-odgoju-i-obrazovanju-u-osnovnoj-skoli`:
    1 definition (čl. 91 st. 10, 'Ocjena rada ravnatelja'), 7 aliases, no circles, no pairs. I read the definitions it
    misses by hand (section 5).
  - `show.py search` for 'kurikul', 'daljnjem tekstu' and 'Ministarstv…', for the adopting bodies and the aliases.

## 2. Proposed candidates

Every quote was copied from `show.py article` output (whitespace aside). Act strings: "Zakon o odgoju i obrazovanju u
osnovnoj školi", gazette "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24" (URL in meta.json: the Ministry's PDF of
20/17, and for provisions 11/24 wrote, its PDF of 11/24). Framework: "Okvirni zakon o osnovnom i srednjem obrazovanju u
Bosni i Hercegovini", "Službeni glasnik BiH 18/03" (the URL BIH-0298 uses).

### C1. School-starting age: six by 31 August (ŽZH) vs six by 1 April (framework)

Title: *School-starting age: compulsory education begins in the calendar year in which the child turns six by 1 April, one
year earlier only on the parents' initiative or with their consent (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 16
st. 2, 4) vs Županija Zapadnohercegovačka enrols in the first grade the children who are six by 31 August of the current
year, makes parents enrol the child in the prescribed time and fines a parent who does not (Zakon o odgoju i obrazovanju u
osnovnoj školi čl. 44 st. 1, čl. 45 st. 1, čl. 102 st. 3)*.

- Kind: `duty_conflict`. Scope: `entity_vs_state`. Severity: **high**. It affects every child born 2 April–31 August,
  every year.
- Shape: BIH-0289 (RS, certified, 'do 31. avgusta'); also BIH-0551, BIH-0658, BIH-0697 and BIH-0726.

Norms:

1. Okvirni zakon, čl. 16 st. 2: "Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava
   šest godina života"
2. Okvirni zakon, čl. 16 st. 4: "Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja i uz konsultacije s
   drugim stručnim i nadležnim institucijama, mogu dozvoliti jednu godinu ranijeg ili odgođenog početka obaveznog
   obrazovanja, ukoliko je to u najboljem interesu djeteta."
3. ŽZH, čl. 44 st. 1: "U prvi razred osnovne škole upisuju se djeca koja do 31. kolovoza tekuće godine imaju navršenih šest
   godina života."
4. ŽZH, čl. 45 st. 1: "Roditelji/skrbnici su dužni u propisanom roku upisati dijete u osnovnu školu te se brinuti da
   redovito pohađa nastavu i obavlja druge školske obveze."
5. ŽZH, čl. 102 st. 3: "Novčanom kaznom od 100,00 KM do 5000,00 KM kaznit će se roditelj, odnosno skrbnik, koji bez
   opravdanog razloga ne upiše dijete u školu"
6. Context. ŽZH čl. 14 st. 2: "Odgoj i obrazovanje u osnovnoj školi počinje upisom u prvi razred i obvezno je za svu djecu,
   u pravilu, od šeste do petnaeste godine života." ŽZH čl. 44 st. 2 leaves to the minister's rulebook the 'razloge zbog
   kojih se može odgoditi upis u toj godini'. ŽZH čl. 45 st. 8: the director reports parents who do not meet st. 1.
7. Binding. Okvirni zakon, čl. 1 st. 16: "Organi vlasti nadležni za organiziranje obrazovnog sistema u Brčko Distriktu
   BiH, Republici Srpskoj, Federaciji BiH i kantonima, u skladu sa ustavom (u daljem tekstu: nadležne obrazovne vlasti) …
   obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom". čl. 59 st. 3: "Svi zakoni u entitetima,
   kantonima i Brčko Distriktu BiH, kao i drugi odgovarajući propisi iz oblasti obrazovanja uskladit će se s odredbama ovog
   zakona". The ŽZH act names the framework law itself. čl. 4 tač. f: "u skladu s ovim Zakonom, Okvirnim zakonom o osnovnom
   i srednjem obrazovanju u Bosni i Hercegovini (u daljnjem tekstu - Okvirni zakon)". čl. 23 st. 2 ties the subject
   curricula to "člancima 42. i 43. Okvirnog zakona".

Draft explanation.

- **Who is bound.** Parents must enrol the child 'u propisanom roku' (čl. 45 st. 1) and are fined if they fail without
  justified reason (čl. 102 st. 3). The director reports them (čl. 45 st. 8).
- **How ŽZH reads.** čl. 44 st. 1 makes the first grade the grade of every child who is six by 31 August of the year of
  enrolment, the same cut-off as RS in BIH-0289.
- **How the framework reads.** On the cut-off reading certified in BIH-0289, BIH-0551 and BIH-0258, compulsory education
  begins in the first calendar year by whose 1 April the child is six. A start one year earlier is the 'jednu godinu ranijeg
  … početka' of st. 4. It is lawful only on the parents' initiative or with their consent.
- **Witness.** A child born on 15 May 2020 in Ljubuški, whose parents ask for nothing.
  - ŽZH: the child is six on 15 May 2026, before 31 August 2026. It is enrolled in the first grade in 2026 (school year
    2026/27), and the parents must enrol it.
  - Framework: the child is six after 1 April 2026, so compulsory education begins in 2027.
  - No conduct honours both. Enrolling in 2026 without the parents' initiative or consent is the earlier start the
    framework does not allow. Not enrolling breaks čl. 45 st. 1 and is fined under čl. 102 st. 3.
- **Controls.** Born in February 2020: both laws start in 2026. Born in October 2020: six after 31 August 2026 and by
  1 April 2027, so both start in 2027.
- **ŽZH exceptions.** The act itself has no deferral. Its reasons are left to a rulebook (čl. 44 st. 2), which is not in
  corpus and cannot change the law. 'Bez opravdanog razloga' in čl. 102 st. 3 does not remove the duty of čl. 45 st. 1, and
  the witness has no reason.
- **Priority.** Two legal orders. Neither law is the special or the later one with respect to the other, and neither
  defers to the other. Whether the State can bind the cantons in education is left open, as in BIH-0553 and BIH-0555. The
  framework binds on its own words, and this act names it (čl. 4 tač. f, čl. 23 st. 2).

Doubts:

1. čl. 44 st. 1 is written as a description ('upisuju se djeca'). The duty comes from čl. 45 st. 1 ('u propisanom roku')
   with čl. 102 st. 3. The 'propisani rok' is in the enrolment rulebook (čl. 44 st. 2), which is not in corpus. It sets
   when, not whom.
2. čl. 14 st. 2 ('u pravilu, od šeste do petnaeste godine života') is a loose description of the band, as BIH-0258 and
   MH-176 read such words. Read ordinally ('šeste godine' = the sixth year of life), it would point earlier still.

### C2. Pupil of grades I–V with three or more failing grades: moves up (čl. 34) vs repeats (čl. 68 st. 5 tač. a)

Title: *Pupil of the first five grades who ends the teaching year with three or more final 'nedovoljan (1)' grades: moves
up 'bez obzira na utvrđene ocjene' and may repeat only on the parents' request (Zakon o odgoju i obrazovanju u osnovnoj
školi čl. 34 st. 1, 2) vs 'Učenik ponavlja razred … ako ima tri ili više zaključnih ocjena nedovoljan (1)' (čl. 68 st. 5
tač. a)*.

- Kind: `duty_conflict`. Scope: `intra_act`. Severity: **medium**.
- Shape: BIH-0698 (ZDK, grades II–III 'jednu ili više … prevode se' vs 'tri i više … ponovi razred'); BIH-0554 (ŽP,
  certified, crossed conditions).

Norms (all ŽZH):

1. čl. 34 st. 1: "Učenici prvih pet razreda osnovne škole ne polažu popravni ispit, nego prelaze u viši razred, bez obzira
   na utvrđene ocjene."
2. čl. 34 st. 2: "Učenik prvih pet razreda može ponavljati razred samo na zahtjev roditelja, a odluku po zahtjevu
   roditelja donosi razredno vijeće."
3. čl. 68 st. 5 tač. a: "Učenik ponavlja razred: … a) ako ima tri ili više zaključnih ocjena nedovoljan (1)"
4. Context. čl. 68 st. 1: "Učenik od šestog do devetog razreda upućuje se na popravni ispit ako na kraju nastavne godine
   ima ocjenu nedovoljan (1) iz najviše dva nastavna predmeta." čl. 62 st. 1: "Ocjene iz nastavnih predmeta utvrđuju se
   opisno i brojčano." čl. 63: the scale with 'nedovoljan (1)'. čl. 64 st. 8: the class council sets the general success of
   grades I–V. čl. 33 st. 2 speaks of failing grades during the year.

Draft explanation.

- **Who is bound.** The school, whose class council sets the general success of grades I–V (čl. 64 st. 8) and decides
  repetition on request (čl. 34 st. 2). The decision for the pupil: move up or repeat.
- **Witness.** A fourth-grader in Grude, in the fourth grade for the first time, ends the 2025/26 teaching year with final
  'nedovoljan (1)' grades in Croatian, mathematics and English. The parents make no request.
  - čl. 34 st. 1: the pupil moves up, 'bez obzira na utvrđene ocjene'. st. 2: repetition only on the parents' request,
    and there is none.
  - čl. 68 st. 5 tač. a: the pupil repeats. Its words carry no grade limit and do not depend on a remedial exam.
  - No conduct honours both.
- **Priority.** The conditions cross. A fourth-grader with one failing grade falls only under čl. 34; a seventh-grader
  with three only under čl. 68 st. 5 tač. a. So specialis does not decide (as in BIH-0554 and BIH-0698). One act, one
  version: neither paragraph was changed by 11/24, so there is no posterior. Neither names the other or says 'iznimno'.
- **Controls.** If the parents request repetition and the class council grants it, the pupil repeats and both are met. A
  sixth-grader with one or two failing grades takes the remedial exam (čl. 68 st. 1), outside čl. 34. A fourth-grader with
  one or two failing grades falls under čl. 34 only.

Doubts (stronger than in BIH-0698):

1. čl. 68 is headed 'Popravni ispit'. Its st. 1 is limited to grades VI–IX, and tač. b–c of st. 5 concern the remedial
   exam, which grades I–V do not take (čl. 34 st. 1). Read in context, st. 5 is about grades VI–IX.
2. 'bez obzira na utvrđene ocjene' and 'samo na zahtjev roditelja' can be read as express words excluding grade-based
   repetition in grades I–V. If the parent takes them as an express clause, the pair is settled; but they name no rule they
   override.
3. Whether grades I–V give numerical final grades in practice depends on the minister's assessment rulebook (čl. 62 st. 2,
   not in corpus). The law says 'opisno i brojčano' without a grade limit.

### C2b (variant). Pupil with difficulties: 'ne ponavlja razred' (čl. 69) vs repeats (čl. 68 st. 5 tač. a) or may repeat (čl. 34 st. 2)

Title: *Pupil with difficulties: 'ne ponavlja razred, nego prelazi u viši razred' (Zakon o odgoju i obrazovanju u osnovnoj
školi čl. 69) vs a pupil with three or more final failing grades repeats (čl. 68 st. 5 tač. a), and a pupil of grades I–V
may repeat on the parents' request (čl. 34 st. 2)*.

- Kind: `duty_conflict` (with čl. 68 st. 5 tač. a) and `permission_conflict` (with čl. 34 st. 2). Scope: `intra_act`.
  Severity: **low**.

Norms: čl. 69: "Učenik s teškoćama ne ponavlja razred, nego prelazi u viši razred i nastavlja sa svladavanjem
prilagođenog programa." Also čl. 68 st. 5 tač. a and čl. 34 st. 2, as in C2. And čl. 51 st. 1 (the three groups of
'Učenici s teškoćama', tač. a–c).

Draft explanation.

- **Witnesses.**
  - A seventh-grader with learning difficulties (čl. 51 st. 1 tač. b), following an adapted programme, with three final
    failing grades. čl. 69: moves up; čl. 68 st. 5 tač. a: repeats.
  - A second-grader with developmental difficulties whose parents ask that the child repeat. čl. 34 st. 2: the class
    council may grant it; čl. 69: the pupil 'ne ponavlja razred'.
- **Priority.** The conditions cross again: čl. 69 covers pupils with difficulties at any count of failing grades, and čl.
  68 st. 5 covers any pupil with three or more. So formal specialis does not decide. This differs from ZDK, where the grade
  IX rules were strict subsets.

Doubt: čl. 69 is the plainest exception of the act. Its words negate exactly the outcome of čl. 68 st. 5, and the
heading ('Svladavanje nastave po prilagođenom programu') limits it to pupils graded on an adapted programme. A reader is
likely to settle it as specialis by subject. I list it because a progression schedule with a `bool` 'učenik s teškoćama'
would raise it, and the parent should decide it on the same footing as C2.

### C3. Disciplinary transfer to another school (čl. 71) vs compulsory attendance of the catchment-area school (framework čl. 12)

Title: *Moving a pupil of compulsory school age to another school: attending the particular school is compulsory, an
exemption only as the framework law provides, by the competent ministry on the parents' request in exceptional cases
(Okvirni zakon o osnovnom i srednjem obrazovanju čl. 12 st. 1–3) vs Županija Zapadnohercegovačka lets the teachers' council
impose 'premještaj … u drugu školu' as a pedagogical measure, the school board deciding the parents' appeal finally, and a
pupil so moved for violence 'trajno gubi pravo odgoja i obrazovanja … u toj školi' (Zakon o odgoju i obrazovanju u osnovnoj
školi čl. 71 st. 3, 7–10)*.

- Kind: `permission_conflict`. Scope: `entity_vs_state`. Severity: **medium**.
- Shape: BIH-0728 (BPK, candidate). The ŽZH measure reaches every grade (BPK: VI–IX only). It makes the loss permanent,
  and the Ministry has no part in it.

Norms:

1. Okvirni zakon, čl. 12 st. 1: "Svi učenici u dobi obaveznog pohađanja nastave upisuju se u školu u upisnom području u
   kojem su nastanjeni."
2. Okvirni zakon, čl. 12 st. 2: "Pohađanje određene škole je obavezno, osim ako učenik ne pohađa privatnu školu ili je
   izuzet od pohađanja škole kao što je to predviđeno ovim zakonom."
3. Okvirni zakon, čl. 12 st. 3: "Na zahtjev roditelja djeteta, nadležno ministarstvo može, u iznimnim slučajevima, dijete
   izuzeti od obaveze pohađanja određene škole iz ovog člana, ako je to potrebno da bi se zaštitila prava djeteta i ako se
   nađe da je to najbolje u interesu djeteta."
4. ŽZH, čl. 71 st. 3: "Zbog povreda dužnosti, neispunjavanja obveza i nasilničkog ponašanja učeniku se izriču pedagoške
   mjere: opomena, ukor, strogi ukor i premještaj, koji uključuje premještaj u drugi odjel i/ili u drugu školu."
5. ŽZH, čl. 71 st. 8: "Prilikom izricanja pedagoške mjere premještaj u drugu školu učiteljsko vijeće određuje školu u koju
   se učenik premješta, a koja mora biti na području iste jedinice lokalne samouprave."
6. ŽZH, čl. 71 st. 9: "U tom slučaju učenik trajno gubi pravo odgoja i obrazovanja u tom odjelu odnosno u toj školi."
7. ŽZH, čl. 71 st. 7: "na mjeru premještaj u drugi odjel i premještaj u drugu školu odlučuje školski odbor." čl. 71 st.
   10: "Odluka po žalbi iz stavka (7) ovog članka je konačna."
8. Context. ŽZH čl. 13 st. 5: "Upisno područje je prostorno područje s kojeg se učenik upisuje u određenu osnovnu školu na
   temelju prebivališta ili prijavljenog boravišta." (one school per area). čl. 45 st. 2: the municipal body sees to
   enrolment in the area school. čl. 71 st. 4: no expulsion. Framework čl. 1 st. 16 as in C1.

Draft explanation.

- **Witness.** A seventh-grader of public school A in Posušje, who lives in A's catchment area, assaults another pupil.
  - The teachers' council imposes 'premještaj u drugu školu' to school B in the same municipality, whose area does not
    include the pupil's home (čl. 71 st. 3, 8). The parents appeal; the board confirms, finally (st. 7, 10). Under st. 9 the
    pupil permanently loses the right to education in A.
  - ŽZH allows, indeed orders, attendance at B. The framework makes attendance at A compulsory. Its only departures are a
    private school or the ministry's exemption, on the parents' request, in exceptional cases, to protect the child's rights.
    None applies.
  - ŽZH allows what the framework forbids.
- **Controls.** A transfer to another class of A: no collision. A move on the parents' request: C4.
- **Within ŽZH.** čl. 71 is the special rule against čl. 45 st. 2–5. I note one edge: a transferred pupil whose family
  later moves into A's area, where čl. 45 st. 3 ('škola na čije se upisno područje učenik doselio dužna je upisati
  učenika') meets st. 9 ('trajno gubi pravo'). It is not proposed (section 4).
- **Priority and binding.** As C1.

Doubts (as BIH-0728):

1. Framework čl. 12 may be read as a rule on enrolment and free movement (čl. 11) that leaves school discipline to cantonal
   law (čl. 38, 50, 55 st. 2). Then there is no collision. Against it: st. 2 speaks of attendance and closes the exceptions
   with 'kao što je to predviđeno ovim zakonom'.
2. Whether a transfer is an 'izuzeće' from attending the school.
3. The measure's grounds and procedure are in a minister's rulebook (čl. 71 st. 5), which is not in corpus.

### C4. Enrolment outside the catchment area: the municipal body, 'iz opravdanih razloga' (čl. 45 st. 4–5) vs the competent ministry only (framework čl. 12 st. 2–3)

Title: *Leaving the catchment-area school: only by the competent ministry, in exceptional cases, where needed to protect
the child's rights and in its best interest (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 12 st. 2–3) vs Županija
Zapadnohercegovačka lets the municipal/city body for education approve, on the parents' request and 'iz opravdanih
razloga', a first enrolment in or later transfer to a school outside the catchment area (Zakon o odgoju i obrazovanju u
osnovnoj školi čl. 45 st. 4–5)*.

- Kind: `permission_conflict`. Scope: `entity_vs_state`. Severity: **low**.
- Shape: BIH-0298 (RS, certified: the local service's consent is not the framework's exemption); BIH-0659 (TK,
  candidate).

Norms:

1. Okvirni zakon, čl. 12 st. 1, 2 and 3, as in C3.
2. ŽZH, čl. 45 st. 4: "Iz opravdanih razloga, na zahtjev roditelja/ skrbnika, učeniku se može odobriti prvi upis ili
   kasniji prelazak u drugu školu koja ne obuhvaća upisno područje na kojem učenik živi."
3. ŽZH, čl. 45 st. 5: "Odluku o zahtjevu za prvi upis ili kasniji prelazak u drugu školu koja ne obuhvaća upisno područje
   na kojem učenik živi donosi nadležno općinsko/gradsko tijelo za pitanja obrazovanja."
4. Context. ŽZH čl. 58 st. 4: the founder does not bear the transport of a pupil the parents enrol outside the area.
   Framework čl. 1 st. 16.

Draft explanation.

- **Witness.** Parents in Široki Brijeg ask that their first-grader be enrolled in the school of another catchment area,
  near the grandparents who look after the child in the afternoons. The municipal body for education finds the reason
  justified and approves (st. 4–5). The Ministry takes no part.
  - ŽZH permits the enrolment.
  - The framework makes the area school compulsory unless the competent ministry exempts the child. As BIH-0298
    holds, a local body's consent is not that exemption, since st. 3 names 'nadležno ministarstvo'.
- **The open term.** 'Iz opravdanih razloga' is decided by the municipal body (an open term in the permission's scope,
  `Determined` in the witness). The collision does not depend on it: even where the reason would also meet the framework's
  test, the deciding body differs.
- **Priority.** As C1.

Doubts:

1. As BIH-0298: framework čl. 50 st. 1–2 leaves organisation to cantonal law. But čl. 12 states the rule and its only
   exemption.
2. In the ŽZH the cantonal Ministry plays no role at all, so the act gives no route for the framework's exemption either.
   That does not change the collision.

### C5. Religious education: a change or withdrawal only at the start of a school year (čl. 11 st. 2) vs attendance only while it accords with convictions (framework čl. 9 st. 2)

Title: *Leaving religious education during the school year: pupils attend religious classes only if they accord with their
or their parents' convictions (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 9 st. 2) vs in Županija
Zapadnohercegovačka a chosen religious education is a compulsory subject until the end of primary school, unless the parent
asks at the start of the school year to stop or to change it (Zakon o odgoju i obrazovanju u osnovnoj školi čl. 11 st. 2)*.

- Kind: `permission_conflict`. Scope: `entity_vs_state`. Severity: **low**.
- Shape: BIH-0555 (ŽP, certified). The words are near identical: ŽP 'na početku neke školske godine', ŽZH 'na početku
  školske godine'.

Norms:

1. Okvirni zakon, čl. 9 st. 2: "Imajući na umu različitost ubjeđenja/vjerovanja u BiH, učenici će pohađati časove
   vjeronauke samo ako su u skladu s njihovim ubjeđenjem ili ubjeđenjima njihovih roditelja."
2. ŽZH, čl. 11 st. 2: "Za učenika čiji roditelj/skrbnik izabere određeni vjeronauk nastava vjeronauka postaje obvezan
   predmet do kraja osnovnoškolskog obrazovanja, osim ako roditelj/skrbnik na početku školske godine ne zatraži prekid
   pohađanja nastave vjeronauka ili promjenu vrste vjeronauka."
3. Context. ŽZH čl. 11 st. 1 (the choice at enrolment) and st. 3 (a substitute subject). čl. 47 st. 3 tač. a, the pupil's
   duty: "pohađanje obveznog dijela programa i drugih oblika odgojno-obrazovnog rada koje je izabrao". čl. 45 st. 1 and čl.
   102 st. 3 (regular attendance, fine). Framework čl. 9 st. 4 and čl. 1 st. 16.

Draft explanation.

- **Witness** (as BIH-0555). Parents chose Catholic religious education at enrolment. In November of the third grade the
  parents and the child tell the school that the classes no longer accord with their convictions, and ask that the child
  stop.
  - ŽZH: the subject stays compulsory until the start of the next school year.
  - Framework: the child may stop now.
  - Read as BIH-0555 reads it (the framework grants the weaker permission not to attend; the conviction is an open term,
    determined by the declaration).
- **Controls.** A request at the start of the year, or classes that still accord with the convictions: no collision.
- **Priority.** As C1.

Doubts: as BIH-0555 (the 'samo ako' reading; the conviction as an open term).

### C6 (weakest). Acting director appointed by the minister (čl. 91 st. 7) vs the board appoints the director of a public school (framework čl. 52 st. 1)

Title: *Who appoints the person who leads a public school after the director is dismissed or where the board cannot
propose a director: the school board (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 52 st. 1) vs the minister of
Županija Zapadnohercegovačka appoints an acting director, with all the director's powers, for up to six months, renewable
for six more (Zakon o odgoju i obrazovanju u osnovnoj školi čl. 91 st. 7, 8)*.

- Kind: `duty_conflict`. Scope: `entity_vs_state`. Severity: **low** (medium if an acting director is a 'direktor' in the
  framework's sense).
- Shape: BIH-0553 (ŽP, certified: the minister himself appoints the director in two fallback cases) and BIH-0292.

Norms:

1. Okvirni zakon, čl. 52 st. 1: "Direktora javne škole imenuje školski odbor, po proceduri koja se bliže uređuje zakonima
   entiteta, kantona, Brčko Distrikta BiH i općim aktima škole."
2. ŽZH, čl. 91 st. 7: "U slučaju razrješenja ravnatelja ili ako školski odbor ne može dati prijedlog za imenovanje
   ravnatelja, ministar imenuje vršitelja dužnosti ravnatelja na rok koji ne može biti duži od šest mjeseci."
3. ŽZH, čl. 91 st. 8: "Za vrijeme obavljanja dužnosti vršitelj dužnosti ravnatelja ima sve ovlasti ravnatelja."
4. Context. ŽZH čl. 91 st. 3: "Ravnatelja imenuje i razrješava školski odbor uz prethodno pribavljenu suglasnost
   ministra, osim u slučaju iz stavka (6) ovog članka." st. 6 and st. 12 (the minister dismisses). čl. 89 st. 3 tač. j.
   čl. 94 st. 2: a commission the minister appoints has the board's powers 'osim prava na imenovanje ili razrješenje
   ravnatelja'. čl. 91 st. 13 distinguishes 'ravnatelja, odnosno vršitelja dužnosti ravnatelja'.

Draft explanation.

- **Witness.** The director of a public primary school founded by a municipal council gets two consecutive 'ne
  zadovoljava' ratings. The minister dismisses him (st. 12) and appoints an acting director for six months (st. 7), who
  leads the school with all the director's powers (st. 8). The board appoints no one.
- **The two rules.** The framework fixes the board as the organ that appoints the head of a public school. ŽZH fixes the
  minister.
- **Controls.** When the board appoints a director with the minister's consent (st. 3), the two agree. Consent is
  procedure, as BIH-0553 treats it.

Doubts (why it is the weakest):

1. The framework names the 'direktor'. An acting director is an interim office, and ŽZH distinguishes the two (st. 13).
   Earlier readers compared only who appoints the director (BIH-0553, BIH-0292). They passed over boards appointing acting
   directors (`mh-176-zdk-secondary.md`). None compared a minister appointing one.
2. Framework čl. 50 leaves procedures to cantonal law. An interim appointment while the board cannot act (the 'ne može dati
   prijedlog' limb) is close to the 'substitute appointment … implied' that BIH-0553 doubt 3 mentions. The dismissal limb is
   stronger, since a functioning board is passed over.
3. Dismissal by the minister (st. 6, 12) is not compared: the framework says nothing on dismissal (MH-158).

### C7 (weak). School board: a Government member and no local-community member (čl. 93 st. 1, 3) vs representation of staff, founder, local community and parents (framework čl. 51 st. 3)

Title: *Board of a public primary school: members chosen from staff, founder, local community and parents 'po principu
ravnopravne zastupljenosti' (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 51 st. 3) vs Županija Zapadnohercegovačka
fixes five members: one each for the Government, the founder and the parents, and two for the teachers' council, with no
member for the local community (Zakon o odgoju i obrazovanju u osnovnoj školi čl. 93 st. 1, 3)*.

- Kind: `duty_conflict`. Scope: `entity_vs_state`. Severity: **low**.
- Shape: the BIH-0259 family, rejected on MH-489's reading. That reading is: every group represented, none more than one
  member ahead. ŽZH fails its first limb, where the USK, RS and Brčko boards met it. BPK's board (2 staff, 1 parent, 1 local
  community, 1 Government, per `documentation/screening/mh-185.json`) keeps the local-community seat.

Norms:

1. Okvirni zakon, čl. 51 st. 3: "Članovi školskog odbora biraju se iz reda osoblja škole, osnivača škole, lokalne
   zajednice i roditelja, u skladu sa zakonom propisanom procedurom, a po principu ravnopravne zastupljenosti predstavnika
   navedenih struktura."
2. ŽZH, čl. 93 st. 1: "Školski odbor osnovne škole ima pet članova."
3. ŽZH, čl. 93 st. 3: "Sastav školskog odbora je: a) jedan član – predstavnik Vlade b) jedan član – predstavnik osnivača
   c) dva člana – predstavnici učiteljskog vijeća d) jedan član – predstavnik roditelja učenika škole."
4. Context. ŽZH čl. 93 st. 2, 4–5 (Ministry's competition; proposals of 'nadležna tijela'; the minister appoints).
   čl. 93 st. 8 (private schools: two teachers, one parent, two the founder appoints). čl. 15 st. 1 (founders: the Assembly
   or a municipal/city council).

Draft explanation.

- **Who is bound.** The Ministry and the minister, who appoint the board (čl. 93 st. 4–5) in the fixed slots of st. 3.
- **Witness.** A public primary school founded by the Skupština Županije. Its board has a Government member and a
  founder's member, both for the canton, two teachers' council members and one parent member. No member stands for the
  local community. On MH-489's reading, the framework requires every listed group to be represented. No board ŽZH allows
  meets that, because every seat is tied to a structure and none to the local community.
- **Private schools** (st. 8) can comply: the founder may appoint a local-community member to one of its two seats.

Doubts:

1. If 'iz reda lokalne zajednice' means a resident of the community, the Government or the founder could name a local
   resident, and a board meeting both exists.
2. For a school founded by a municipal council, the founder's representative may be taken to stand for the local
   community. The witness then needs a canton-founded school, a case čl. 15 st. 1 allows.
3. MH-489's reading was made for boards that had all four groups. Whether an extra group (the Government) may displace one
   was not decided.

## 3. MH-211 leads (`mh-211-zzh-education.md`, "Zakon o odgoju i obrazovanju u osnovnoj školi"), each dispositioned

| Lead | Disposition | Reason |
|---|---|---|
| čl. 15 st. 3 'Elaborat iz stavka (3)', st. 8 'stavka (3) i stavka (8) točka d)', st. 10 'stavaka (5) i (10)', st. 11 'stavka (8)' | mechanical (section 6) | Each points to an existing but wrong paragraph (st. 2, st. 2 and st. 7 tač. d, st. 4 and 9, st. 7). Read literally, st. 8, 10 and 11 have no object, but only because of the reference. MH-176's parent kept that shape out of findings (ZDK čl. 19 st. 12, C5 dropped as mechanical). The substance survives: the consent to start work is in čl. 17 st. 3. |
| čl. 15 st. 1 (only the Assembly and municipal/city councils found schools) vs fees waived 'za škole iz stavka (1)' | dropped | The act contemplates other founders. čl. 1 st. 2 ('osnovne škole i druge pravne osobe koje imaju odobrenje za rad'); čl. 91 st. 9 ('Ravnatelj osnovne škole koju je osnovala fizička ili pravna osoba'); čl. 93 st. 8 ('Školski odbor privatnih osnovnih škola'); and the general law on institutions applies (čl. 1 st. 4). The fees apply to those founders. st. 1 lists the public ones. Against framework čl. 30 (private founders): no collision on that reading. |
| čl. 20 st. 5 (minister adopts the act of abolition if the founder does not within 60 days) | dropped | An express fallback power after the founder's 60 days. No conduct is both required and forbidden. Whether an executive organ may substitute for the Assembly is a question under the cantonal constitution, which is not in corpus. The `competence` kind covers a legal order acting outside its constitutional competence, not this. The framework does not regulate abolition. |
| čl. 4 tač. d (free textbooks, a principle) vs čl. 6 st. 4 as amended by 11/24 ('ako su osigurana sredstva u Proračunu Županije') | dropped | The budget condition was already in 20/17; 11/24 čl. 3 st. 1 only added 'ili Ministarstvo' (edit list). The principle covers the materials 'kojim škola raspolaže'. čl. 6 st. 4 conditions a duty and forbids nothing. Framework čl. 18 is a duty to take measures ('preduzimaju sve neophodne mjere … naročito u pogledu osiguranja pristupa besplatnim udžbenicima'), open in content. No situation where no conduct honours both. |
| čl. 83 st. 6 'propisan člankom 79. stavak (1) i (3)' | mechanical | čl. 77 st. (1) and (3) are meant (employment with or without a competition). Read literally, the one-year bar names a move between schools, which a dismissed person cannot make, so it is empty only through the wrong reference. Also st. 5 ('ne mogu dalje obavljati … rad') read with st. 6 is a bar in this employment, not a permanent one. |
| čl. 102 st. 1–2 tač. b cites čl. 23 for a curriculum 'kojeg nije donio ministar'; čl. 23 as replaced by 11/24 names no adopter; tač. a 'suglasnost' (čl. 17 st. 3: a finding) | mechanical / dropped | The offence's words are self-contained ('kojeg nije donio ministar'); only the citation no longer supports it (cf. BIH-0581, rejected). The minister adopts implementing regulations (čl. 103 st. 1), the minority and special plans (čl. 10 st. 2, čl. 51 st. 3). Whether a 2024 transitional article of 11/24 says more cannot be read (čl. 20–24 not in corpus). tač. a: čl. 15 st. 11 is the minister's 'suglasnost', čl. 17 st. 3 the finding; naming changes no situation (as MH-158 for ŽP čl. 91 tač. 1). |
| čl. 89 st. 4 (every board decision on the director's proposal, also his own appointment and dismissal, st. 3 tač. j) | dropped | A procedural condition on board decisions, not a duty no conduct can meet. When the post is vacant, the acting director proposes, 'ima sve ovlasti ravnatelja' (čl. 91 st. 8); after founding, the temporary director (čl. 16 st. 1). An unwilling director can be dismissed by the minister (čl. 91 st. 6, 12). The board's duties that need a proposal (e.g. čl. 91 st. 7, the competition) can be met. A power conditioned on another organ's act is not a defect kind. Framework čl. 52 is met (the board appoints). |
| čl. 104 st. 2–3 order the school to elect the board and the director, against čl. 93 (Ministry, minister) and čl. 91 (board) | dropped | čl. 93 st. 2 already had the Ministry run the competition in 20/17, so the tension is original. The school does its part under čl. 93: the director informs the Ministry (st. 17), and the teachers' council and parents give proposals as 'nadležna tijela' (st. 4). The outcome depends on the Ministry, and a duty that depends on another body's act is not impossible (MH-176, the Zavod's consent). st. 3: the board is the school's organ that appoints (čl. 91 st. 3). Both spent: 24 May 2018, and three months after the board. |
| čl. 105 st. 2 (300 ECTS within three years) vs st. 1 ('bez obzira na stupanj stručne spreme') and čl. 76 st. 2 (VI/1 for class teachers) | dropped | st. 2 is the special rule for the narrower class (first-cycle 180/240 ECTS holders) inside the transitional article. Specialis settles it, and it was meetable (a 60–120 ECTS master's in three years). čl. 76 st. 2 is a pre-Bologna VI/1 qualification, not a first-cycle Bologna degree, so it does not overlap. Spent since 24 November 2020. ('neodređeno radno vrijeme': a slip, section 6.) |
| čl. 72 st. 9 lists st. (6), a permission ('može opravdati'), among the parent's obligations | mechanical | The rule has cases through st. 2, 3 and 5. Not justifying an absence within seven teaching days is the event of st. 7, also covered. No defect kind. |
| čl. 76 st. 12 (11/24) applies čl. 75 (professional exam, pedagogical education) to the e-matica coordinator | dropped | Conditions that can be met (a qualified teacher meets them). A requirement stricter than the post needs is policy, not a defect. |
| čl. 74 st. 2 tač. f (no confirmed indictment for any offence) vs tač. h (no indictment raised for child-abuse offences) | dropped | Cumulative conditions with different standards. tač. h is stricter for its offences ('podignuta' before confirmation). Every candidate can be tested against both; no collision. |
| čl. 1 st. 1 'Zakonom o odgoju i obrazovanju u osnovnim školama' vs the title '… u osnovnoj školi' | mechanical | Name slip. |

One note from the secondary-law side: the secondary lead says moves between schools 'now have no rule' after 11/24 replaced
secondary čl. 88. Primary čl. 79 st. 1 governs 'Zaposlenici primljeni na neodređeno vrijeme u osnovnim i srednjim školama
Županije', so secondary-school staff move under the primary law. For the secondary reader. (MH-3499: secondary čl. 88 was never replaced; the
correction 13/24 makes the new text čl. 88a.)

## 4. Considered and dropped

- **čl. 102 st. 1–2 tač. f**, 'ako primi uposlenika u radni odnos u skladu sa člankom 77. ili s njim sklopi ugovor o djelu
  bez suglasnosti Ministarstva'. The reading decides it:
  - A. 'Bez suglasnosti' governs both limbs. Then limb 1 ('in accordance with čl. 77' and 'without consent') can never hold,
    because every hiring under čl. 77 needs the Ministry's consent (st. 2, 3; st. 5 is the minister's own rješenje; čl. 78
    st. 3).
  - B. It governs only the service contract. Then limb 1 fines lawful hiring, against čl. 77.
  - C. 'U skladu sa' is a slip for 'suprotno', or means 'in the form čl. 77 regulates'. The norm's extraction reads it so
    ('hiring without the consent čl. 77 requires').
  
  The item stays live through limb 2, and MH-176's rule keeps dead limbs of a list out. Not proposed. The parent may weigh
  a low `dead_rule` on reading A. The same wording is in secondary čl. 111 (other reader).
- **čl. 78 st. 4** (unassigned staff). Sentence 1 terminates the fully unassigned who cannot be placed; sentence 2 gives
  those hired before the law a decision on remaining duties and an annex.
  - If 'ostali bez tjednih obveza' means fully, sentence 2 is a subset of sentence 1: specialis.
  - If it means partly, the two do not overlap.
  - Only if it means 'partly or fully' (as the st. 1 definition says 'djelomice ili potpuno') do they cross, at a pre-2017
    hire who is fully unassigned. Then st. 1's 'do dana stupanja na snagu ovoga Zakona' may limit all unassigned staff to
    pre-2017 hires, which would make sentence 1 the narrower one.
  
  Three readings, two of them reconciling. The text is identical in secondary čl. 87. Not proposed. Ambiguous (section 7).
- **čl. 71 st. 9 vs čl. 45 st. 3.** A pupil moved out of school A for violence whose family later moves into A's area: A
  'dužna je upisati učenika', yet the pupil 'trajno gubi pravo … u toj školi'. The conditions cross, but st. 9 is written
  as the exception for that pupil and school ('trajno'), and the case is rare. Not proposed. It rides on C3 if C3 is kept.
- **čl. 31 st. 2 (20/17) vs čl. 32 st. 1 as replaced by 11/24.** The director may extend daily and weekly teaching 'dulje
  od propisanog stavkom (1) ovog članka i člankom 32. stavak (1)', with the minister's consent. čl. 32 st. 1 (2024) caps
  the load at 'ne može iznositi više od 25 sati tjedno … i 30 sati tjedno'. čl. 31 st. 2 names čl. 32 st. 1 expressly, and
  the amending legislator left that reference in place. An express exception, settled. Unlike the secondary lead (čl. 40
  st. 2 vs čl. 41 st. 1), the primary čl. 31 st. 2 cites the cap's paragraph by number.
- **čl. 53 st. 1** (pupils with greater difficulties 'obavlja se u posebnim ustanovama', 'a može se obavljati i u drugim
  ustanovama') vs framework čl. 19 st. 1–2 (special institutions only where regular schooling is impossible). The finding
  of 'veće teškoće' and of the appropriate education is the enrolment procedure of the minister's rulebook (čl. 44 st. 2,
  čl. 52 st. 2), which can apply the framework's test. 'Drugim ustanovama' includes the regular school. Not proposed, as
  MH-176 (ZDK secondary) and MH-167 (TK preschool) decided.
- **Deferral of school start** (čl. 44 st. 2: reasons by rulebook) vs framework čl. 16 st. 4. The law names no deciding
  body and no initiative; the rulebook is not in corpus. No determinate collision (as ZDK, MH-176). No earlier-start rule
  either: the framework's 'mogu dozvoliti' is a permission the canton need not use.
- **Director appointment and dismissal.** The board appoints with the minister's consent (čl. 91 st. 3, čl. 89 st. 3 tač.
  j), which meets framework čl. 52 st. 1. The minister dismisses under st. 6 and 12; the framework says nothing on
  dismissal. st. 3 excepts only st. 6, but st. 12 (two 'ne zadovoljava') is a case of not meeting duties, so it falls under
  st. 6. Private schools (st. 9, founding act or statute) are the special rule. Only the acting director is proposed (C6).
- **Board procedure** (čl. 93 st. 2, 4, 5: Ministry competition; the minister appoints from the list if the bodies are late
  or the candidates equal the seats) vs framework čl. 53 st. 3 tač. f (the parents' council 'kandiduje i bira'). This is a
  procedure the framework leaves to law (čl. 51 st. 3), as MH-146, MH-167 and MH-176 dropped it. The equal-number case
  (no proposal at all) is the strongest form of it, noted for the parent.
- **Board dismissed, minister's commission** (čl. 94 st. 1–3, at most six months, without the power over the director) vs
  framework čl. 51 st. 1. An interim measure the framework does not regulate (as MH-158).
- **Board composition, national and gender balance** (čl. 93 st. 13) vs framework čl. 51 st. 4 ('u principu … 1991').
  Open measures, unsupported (section 5).
- **Hiring autonomy** (framework čl. 41 st. 1, 'u skladu s važećim propisima, a naročito u pogledu zapošljavanja') vs
  Ministry consent for hiring (čl. 77 st. 2–3, čl. 78 st. 3, fine čl. 102 tač. f). The framework defers to the regulations.
- **Annual programme and general acts.** The teachers' council proposes the annual programme (čl. 29 st. 4) and the code
  and house rules (čl. 43 st. 1, 4); the director proposes all board decisions (čl. 89 st. 4, st. 3 tač. l; čl. 90 st. 3
  tač. a, b). The director chairs the council and signs its acts (čl. 95 st. 2), so one proposal meets both (as MH-158).
- **Network and catchment areas.** The network, of which the areas are part, is proposed by the municipal council and set
  by the Government (čl. 13 st. 2, 4); the council must adopt the catchment-area decision (st. 6). Successive steps (as
  MH-176 for ZDK čl. 19).
- **School of special interest** (čl. 8 st. 3) vs the minister's approval of classes 'u skladu s … standardom' (čl. 38
  st. 2, čl. 39 st. 3). čl. 8 st. 3 is the narrower rule, with municipal funding (st. 2). Settled.
- **Trainees and volunteers vs the professional exam** (čl. 75 st. 2 tač. b; čl. 80 st. 1–3; čl. 81 st. 1; čl. 77 st. 6,
  11/24). The trainee regime (čl. 80–81, 'za samostalan rad') is the special rule. Applying čl. 75 to volunteers (čl. 80 st.
  3) is not provably empty: volunteer training counts toward the internship (Zakon o radu čl. 34 st. 2), so a person
  without work experience can hold the exam. A competition for a trainee post does not require the exam, so čl. 77 st. 6
  ('ne prijavi nijedna osoba koja ispunjava sve uvjete natječaja') does not bite. Zakon o radu čl. 32 st. 3 (a trainee
  contract of at most a year 'ako zakonom nije drugačije određeno') against čl. 81 st. 1 ('ne kraće od nastavne godine') is
  settled by its own clause.
- **Labour-law pairs.** čl. 77 st. 9 (dismissal on any final conviction for the listed crimes) vs Zakon o radu čl. 94 tač.
  h (prison 'dužem od tri mjeseca'), and the suspension at 80 % pay (čl. 77 st. 10–11, čl. 85 st. 7): Zakon o radu čl. 1
  ('ako drugim zakonom … nije drugačije određeno') settles them.
- **Foreign nationals** (čl. 12: a right once a stay of 'više od tri mjeseca' is approved) vs framework čl. 4. A condition
  on a right, not a prohibition or a fee (cf. BIH-0352). čl. 4 tač. a makes schooling compulsory for all pupils in the
  canton.
- **Transport.** čl. 58 st. 1 (the local unit organises transport, no distance threshold), čl. 6 st. 3 tač. a (parents
  co-finance) and st. 2 (free for pupils with developmental difficulties, specialis). Framework čl. 16 st. 5 ('besplatno')
  does not speak of transport. čl. 58 st. 4 frees the 'osnivač', who for a canton-founded school never bore the cost:
  drafting (section 6).
- **čl. 30 st. 2 tač. c** (ninth-graders 'koji su ostvarili odličan uspjeh' end after 170 days). The success is set at the
  end of the year (čl. 64 st. 7), so the school must close those grades a week early. Practicable, not a defect kind.
- **čl. 92 st. 4** (the assistant director 'na mandat od četiri godine koji ne može biti duži od mandata na koji je
  imenovan ravnatelj'). The restrictive clause qualifies the four years in one sentence. Settled.
- **čl. 102 st. 1–2 tač. c** (enrolling without the transfer certificate). The relative clause ('koju popunjava škola iz
  koje je došao') limits it to pupils who come from another school. First-graders fall outside it. A pupil from abroad
  continues on the foreign document (čl. 67 st. 1), which the previous school issued. Not an impossible duty.
- **Definitions** (section 5). 'Osnovna škola' as 'Javne ustanove … osnovne škole i druge pravne osobe' (čl. 1 st. 2) beside
  'privatnih osnovnih škola' (čl. 93 st. 8): one definition and a use, not two definitions. 'Javne ustanove' can be read as
  institutions doing a public service (the general law on institutions, not in corpus), so private schools are included.

## 5. Techniques

- **semantic.** Every article read against the others, against the whole framework law, against the secondary law where
  the two meet (čl. 52, 87, 88) and against the Zakon o radu and ZUP articles cited.
  - Proposed: C1, C3, C4, C5, C6 and C7 (entity_vs_state); C2 and C2b (intra_act).
  - `competence`: nothing recordable. čl. 20 st. 5 is an internal allocation under a cantonal constitution not in corpus.
    čl. 102 st. 4 names a 'nadležni općinski sud za prekršaje'; the FBiH misdemeanour and courts laws are not in corpus, so
    it was not compared.
- **finite_case**, enumerated by hand:
  - (i) Progression: grade band (I–V / VI–IX, IX for completion) × number of final failing grades (0 / 1–2 / ≥3) ×
    remedial exam (passed / failed / unjustified absence) × pupil with difficulties (yes/no) × parents' request (yes/no);
    čl. 34, 65, 68, 69. Cells with two outcomes: I–V × ≥3 × no request (C2); difficulties × VI–IX × ≥3, and difficulties ×
    I–V × request (C2b). Empty cells: none. VI–IX with 0, or after a passed exam, move up by implication; IX with all
    passing grades completes (čl. 65).
  - (ii) Pedagogical measures × imposing body × appeal body (čl. 71 st. 3, 7; čl. 89 st. 3 tač. h). Each measure has one
    imposing and one appeal body. The appeal deadline comes from ZUP čl. 227 st. 1 via čl. 2 st. 1 tač. d and st. 2.
    Consistent.
  - (iii) Teaching days (čl. 30 st. 2: 175 / first grade 170 / ninth grade with excellent success 170): specialis.
  - (iv) Qualifications by post (čl. 76 st. 2–5, 7, 9, 10, 12; čl. 86 st. 1; čl. 91 st. 1, 'a) … ili b)' with c and d
    cumulative; čl. 92 st. 3): each post has a rule; the st. 2/3 alternatives are permissions.
  - (v) Who leads the school: director by the board with consent (čl. 91 st. 3); private school by founding act (st. 9);
    acting director by the minister (st. 7, C6); commission without the director power (čl. 94 st. 2).
  - (vi) Board composition, public (čl. 93 st. 3) and private (st. 8): C7.
- **threshold_grid.** Provisions with ages, counts, periods, dates, amounts:
  - ages: čl. 14 st. 2, čl. 44 st. 1, čl. 53 st. 1 ('do 21. godine'), čl. 74 st. 2 tač. b ('starija od 18 godina');
  - counts: čl. 33 st. 2 ('dvije ocjene nedovoljan (1)'), čl. 34, čl. 68 st. 1, 5, čl. 92 st. 1 ('300 i više učenika'),
    čl. 93 st. 1, 3, 8, čl. 15 st. 4, 9, čl. 94 st. 2;
  - shares and means: čl. 64 st. 4, 6 (means 4,50 / 3,50–4,49 / 2,50–3,49 / 2–2,49), čl. 70 st. 1 ('više od 20%'), čl. 77
    st. 11 and čl. 85 st. 7 (80 %);
  - school calendar: čl. 30 st. 1–2, čl. 32 st. 1–3 (25/30 hours, 45 minutes), čl. 82 st. 1, 3 (40 hours, 24 hours);
  - deadlines and periods: čl. 15 st. 2, 5, 7 (31 January, 60 days, 15 June), čl. 20 st. 5 (60 days), čl. 21 st. 1 (one
    school year), čl. 29 st. 4–5 (30 September, 8 days), čl. 30 st. 4 (30 days before), čl. 60 st. 3 (24 hours), čl. 68 st.
    2 (8 days after teaching ends to the end of the school year), čl. 72 st. 6–7 (seven teaching days), čl. 74 st. 2 tač. d
    (three years), čl. 75 st. 4 (a year), čl. 77 st. 4 tač. a (one period / 90 days), st. 5, 6, čl. 78 st. 3, 5, 6
    (30 June), čl. 79 st. 1 (30 June), čl. 81 st. 1–2 (a year), čl. 85 st. 1 (three years), čl. 91 st. 2, 7, 10, 12, čl.
    92 st. 4, čl. 93 st. 4, 10, 17 (15 days, four years, three months), čl. 94 st. 3, čl. 98 st. 2 (ten years), čl.
    103–105 (six months, 60 days, three months, three years);
  - fines: čl. 102 (ranges by addressee, not thresholds).

  **Groups a schedule could take:**
  - (a) **Progression (C2, C2b), eligible, the zdk-os-53 shape.** Measure: the number of final 'nedovoljan (1)' grades at
    the end of the teaching year. Features: grade band enum, with 'prvih pet razreda' (čl. 34 st. 1) and 'od šestog do
    devetog razreda' (čl. 68 st. 1); `bool` 'Učenik s teškoćama' (čl. 69); `bool` parents' request (čl. 34 st. 2); exam
    outcome enum (čl. 68 st. 5 tač. b, c). Rules with their words and endpoints:
    - čl. 34 st. 1 "Učenici prvih pet razreda osnovne škole ne polažu popravni ispit, nego prelaze u viši razred, bez
      obzira na utvrđene ocjene" (every count → move up);
    - čl. 34 st. 2 "Učenik prvih pet razreda može ponavljati razred samo na zahtjev roditelja" (a permission given the
      request, an `unless` on st. 1);
    - čl. 68 st. 1 "ima ocjenu nedovoljan (1) iz najviše dva nastavna predmeta" (1 ≤ n ≤ 2, inclusive 'najviše dva' →
      remedial exam);
    - čl. 68 st. 5 tač. a "ako ima tri ili više zaključnih ocjena nedovoljan (1)" (n ≥ 3, inclusive → repeat; no band);
    - tač. b "ako neopravdano ne pristupi polaganju popravnog ispita", tač. c "ako ne položi popravni ispit" (→ repeat);
    - čl. 69 "Učenik s teškoćama ne ponavlja razred, nego prelazi u viši razred" (→ move up).
    
    Expected raw collisions: I–V × n ≥ 3 (st. 1 vs tač. a); difficulties × n ≥ 3 (čl. 69 vs tač. a); difficulties × I–V ×
    request (čl. 69 vs čl. 34 st. 2). 'najviše dva' and 'tri ili više' meet without a hole.
  - (b) **Acting director's period (triage's 'čl. 91/period'), eligible, months.** čl. 91 st. 7: "ministar imenuje
    vršitelja dužnosti ravnatelja na rok koji ne može biti duži od šest mjeseci" (≤ 6); "Školski odbor je dužan raspisati
    natječaj najkasnije tri mjeseca prije isteka ovog roka" (by month 3 of the term); "Ako i nakon isteka roka od šest
    mjeseci od imenovanja vršitelja dužnosti ravnatelja, iz opravdanih razloga, školski odbor ne provede proceduru
    imenovanja ravnatelja, ministar može ponovno imenovati vršitelja dužnosti ravnatelja na još najviše šest mjeseci" (> 6,
    a further ≤ 6, given 'iz opravdanih razloga', an open term). With čl. 94 st. 3, "Ovlaštenja povjerenstva su privremena i
    traju do izbora novog školskog odbora, a najduže šest mjeseci". The first term and the renewal meet at six months
    without overlap. A grid would show a hole beyond 12 months, or beyond six without 'opravdani razlozi': no rule appoints
    a further acting director. That is a gap lead only. The general law on institutions applies subsidiarily (čl. 1 st. 4)
    and is not in corpus, so no gap can be claimed (as MH-185 and MH-158).
  - (c) **Weekly load, eligible as a `bound`, nothing expected.** čl. 32 st. 1 "ne može iznositi više od 25 sati tjedno za
    razrednu nastavu i 30 sati tjedno za predmetnu nastavu" (a ceiling; feature class/subject teaching) against the
    permission of čl. 31 st. 2 ("može biti i dulje od propisanog stavkom (1) ovog članka i člankom 32. stavak (1)", with
    consent, st. 3) and čl. 19 st. 2 (experimental school). It is an express exception (`unless` with the reading quoted).
  - (d) **Absence justification, eligible, days, nothing expected.** čl. 72 st. 6 "može opravdati izostanke učenika s
    nastave u roku od sedam nastavnih dana od dana izostanka" / st. 7 "ne opravda … u roku od sedam nastavnih dana". These
    are complementary at the same endpoint; 'nastavni dani' is the unit.
  - (e) **Start age (C1).** ŽZH čl. 44 st. 1 "do 31. kolovoza tekuće godine imaju navršenih šest godina života" against
    framework čl. 16 st. 2 "u kalendarskoj godini u kojoj dijete do 1. aprila navršava šest godina života". The measure is
    the birth date against two calendar cut-offs. The earlier start-age findings (BIH-0697, BIH-0726) were recorded
    without a schedule. Whether `run.py` takes a date measure is for the parent.

  **Not schedulable or not a group:**
  - general success bands (čl. 64 st. 4, 6): **unsupported**. A computed arithmetic mean of decimals; the holes 4,49–4,50
    and so on are a rounding question, as MH-158 decided for ŽP.
  - čl. 70 st. 1 ('više od 20% od ukupnog godišnjeg broja sati'): a share of a measure, and one threshold, so no group.
  - fixed-term periods (čl. 75 st. 4, čl. 77 st. 4 tač. a, st. 5, 6, čl. 78 st. 3): different hiring routes in mixed
    calendar units ('godinu dana', 'jedno obrazovno razdoblje', '90 dana', 'do kraja nastavne godine'): unsupported.
  - single thresholds: čl. 92 st. 1, čl. 12, čl. 74 st. 2 tač. b, d.
  - different persons: ages čl. 14, 53, 74; mandates čl. 91 st. 2, 92 st. 4, 93 st. 10.
  - fines (different addressees).
- **dead_rule.** I read the conjunctions and cross-references in every article. None is proposed.
  - Empty only through a wrong reference (mechanical): čl. 15 st. 8, 10, 11; čl. 83 st. 6.
  - A dead limb of a list, the item live through its other limb: čl. 102 tač. f limb 1 on reading A (section 4).
  - Live: čl. 72 st. 9 (other limbs); čl. 58 st. 4 (municipal schools); čl. 80 st. 3 (volunteers can hold the exam); čl.
    91 st. 1 ('ili' between a and b); čl. 92 st. 1 ('ili' since 11/24); čl. 93 st. 8 (on the reading of čl. 1 st. 2,
    section 4); čl. 54 ('članka 70. ili članka 55.', both fit); čl. 79 st. 2 (čl. 78 st. 2–3 fit).
- **impossible_duty.** Every period counted from entry into force is 20/17's own: čl. 103 st. 1–2 and čl. 104 st. 2
  (24 May 2018), čl. 104 st. 1 (23 January 2018), čl. 105 st. 2 (24 November 2020). Each was meetable when enacted. The text
  11/24 inserted (čl. 2 st. 3, čl. 60 st. 5–9, čl. 65a, čl. 76 st. 12, čl. 77 st. 6, 9–11, čl. 79a, čl. 85 st. 6–7, čl.
  95a, and the replaced čl. 23, 32 st. 1, 45 st. 6, 96) holds no deadline counted 'od dana stupanja na snagu ovog Zakona'.
  So the BIH-0556/0557 shape is absent. 11/24's own čl. 20–24 are not in corpus.
  - Event deadlines read, all meetable: čl. 15 st. 2, 5, 7 (they depend on the Ministry and the court, not impossible),
    čl. 20 st. 4–5, čl. 21, čl. 29 st. 4–5, čl. 30 st. 4, čl. 45 st. 6–8, čl. 47 st. 4–5, čl. 60 st. 3–4, čl. 68 st. 2,
    čl. 72 st. 3, 5, 7, 9–10, čl. 78 st. 3, 5, 6, čl. 79 st. 1, čl. 81 st. 2, čl. 91 st. 7, čl. 93 st. 4, 17, čl. 104
    st. 3.
  - Documents: čl. 102 tač. c (section 4), čl. 45 st. 7.
  - čl. 104 st. 2 (the school 'elects' the board) depends on the Ministry (section 3).
- **definition_defect.** `definitions.py` found D001 (čl. 91 st. 10) only. Read by hand:
  - čl. 1 st. 2 'osnovna škola' (alias), čl. 13 st. 1, 5 (network, catchment area), čl. 22 st. 1–2 (educational
    programmes), čl. 33 st. 2–3 (supplementary, additional teaching), čl. 38 st. 3–4 (class and subject teaching; st. 5's
    'Iznimno' subject teaching in grades I–V is an exception, not a second definition), čl. 39 st. 1 (class), čl. 46 st. 1
    (regular pupil), čl. 48 st. 1, čl. 51 st. 1 ('Učenici s teškoćama'; čl. 24 lists who follows adapted programmes, a
    different term), čl. 63, čl. 64 st. 3–6, čl. 74 st. 1 ('Zaposlenici osnovnih škola'), čl. 76 st. 6 (professional
    associates), čl. 78 st. 1 ('Neraspoređeni zaposlenici', the same words as secondary čl. 87 st. 1, so one meaning), čl.
    80 st. 2 (volunteers), čl. 92 st. 2, čl. 95 st. 1–2, 5, 7, 9 (bodies, 'Razrednik'), čl. 95a st. 1, čl. 96 st. 2, čl.
    97 st. 4;
  - aliases: Zakon, Županija, ministar (čl. 1), Ministarstvo (čl. 2 st. 3, 11/24, defined once here), BiH, Okvirni zakon,
    Vlada.
  
  No term has two definitions in one scope; no circle. Two notes, neither a defect kind: 'osnovna škola' as 'javne
  ustanove' beside 'privatnih osnovnih škola' (section 4), and the time clause of čl. 78 st. 1 (one ambiguous definition,
  section 4).
- **gap.** Express domain, čl. 1 st. 1: "Zakonom o odgoju i obrazovanju u osnovnim školama (u daljnjem tekstu: Zakon)
  uređuje se djelatnost osnovnoškolskog odgoja i obrazovanja u Županiji Zapadnohercegovačkoj (u daljnjem tekstu:
  Županija), kao dio jedinstvenog sustava odgoja i obrazovanja, a osobito sljedeće:" (items a–k). Searched, none claimed:
  - progression: every cell has an outcome (finite_case (i));
  - an acting director beyond the renewal (čl. 91 st. 7), with the subsidiary law on institutions not in corpus;
  - appeal deadline for pedagogical measures (ZUP čl. 227 via čl. 2 st. 2);
  - who adopts the general curriculum after 11/24 (a competence question, not a situation without outcome; 11/24 čl. 20–24
    unread);
  - moves between schools (čl. 79, also for secondary staff);
  - private founding (čl. 15 st. 2 onward with čl. 1 st. 4).
- **temporal_scope.** One consolidated version: 20/17 (in force 24 November 2017) with 11/24 (in force 5 June 2024)
  applied. All provisions govern together from 5 June 2024. Pairs of a 2017 and a 2024 provision were read:
  - čl. 31 st. 2 / čl. 32 st. 1: express reference, settled;
  - čl. 102 tač. b / čl. 23: mechanical;
  - čl. 75 st. 2 tač. b / čl. 77 st. 6: an express exception, 'bez položenog stručnog ispita';
  - čl. 77 st. 8 / st. 9–11: special;
  - čl. 6 st. 4: the condition dates from 2017;
  - čl. 92 st. 1: 'ili' added in 2024.
  
  The transitional deadlines of čl. 103–105 are spent (see impossible_duty). čl. 103 st. 3 kept the old regulations in the
  meantime. čl. 106 repeals the Zakon o osnovnom školstvu (6/04 … 17/16), not in corpus. The framework law 18/03 is earlier
  and of another legal order, so no posterior applies. 11/24's own transitional articles (čl. 20–24) could not be read, so
  how 11/24 treats boards, directors or staff already in office is not known.
- **joint_compliance**, by reading; no Collective module:
  - Public board čl. 93 st. 1, 3: 1 + 1 + 2 + 1 = 5, consistent. Against framework čl. 51 st. 3: C7.
  - Private board st. 8: 2 + 1 + 2 = 5, consistent.
  - st. 13 (national composition of the community, gender equality) and framework čl. 51 st. 4: open measures,
    unsupported.
  - st. 14–16 (exclusions): compatible with the slots.
  - Three-member commissions (čl. 15 st. 4, 9; čl. 94 st. 2): no composition rule.
  - Assistant-teacher commission (čl. 76 st. 8: a teacher and all professional associates except the librarian): variable
    size, no count.
  - Protocol signatories (čl. 60 st. 9): a list.
  - Nothing else to report.

## 6. Mechanical, not recorded

- čl. 1 st. 1 'Zakonom o odgoju i obrazovanju u osnovnim školama' (title '… u osnovnoj školi').
- čl. 15 st. 3 'Elaborat iz stavka (3)' (st. 2); st. 8 'naknade iz stavka (3) i stavka (8) točka d)' (st. 2; st. 7 tač.
  d); st. 10 'Povjerenstva iz stavaka (5) i (10)' (st. 4, 9); st. 11 'Na zahtjev iz stavka (8)' (st. 7).
- čl. 83 st. 6 'propisan člankom 79. stavak (1) i (3)' (čl. 77 st. 1, 3).
- čl. 102 st. 1–2 tač. b '- članak 23.' (since 11/24 čl. 23 names no adopter); tač. a 'suglasnost … - članak 15. i 17.'
  (čl. 17 st. 3 is a finding); tač. d names the cooperative and society but not the clubs of čl. 37 st. 3; tač. f 'u
  skladu sa člankom 77.' (section 4).
- čl. 72 st. 9 lists st. (6), a permission, among obligations.
- čl. 58 st. 4 'osnivač nije dužan snositi troškove prijevoza' (the local unit bears transport: čl. 6 st. 3 tač. a, čl. 58
  st. 1).
- čl. 91 st. 3 'osim u slučaju iz stavka (6)' does not name st. 12 (a case of st. 6).
- Terms:
  - 'vijeća učenika' (čl. 47 st. 1 tač. f) vs 'učeničko vijeće' (čl. 61);
  - 'uposlenika' (čl. 102 tač. f) vs 'zaposlenik';
  - 'Ministar' capitalised in the 11/24 text (čl. 60 st. 6–7, čl. 65a, čl. 95a, čl. 96 st. 6);
  - 'Županijskim pedagoški standardom' (11/24's case form, meta.json), čl. 23 st. 2 keeping 'nastavnih planova i programa'
    (meta.json);
  - '(u daljnjem tekstu - Okvirni zakon)' (čl. 4 tač. f);
  - čl. 104 st. 1 'od dana stupanja na snagu' without 'ovog Zakona'.
- Printing (meta.json and read): heading 'Članka 68.'; čl. 77 st. 4 'e) e)'; čl. 77 st. 1 ',u pravilu,'; čl. 75 st. 5
  'pedagoškopsihološko'; čl. 79a 'uvijete'; čl. 95a st. 1 opening '„'; čl. 105 st. 2 'na neodređeno radno vrijeme'; čl. 42
  st. 2, čl. 76 st. 2, čl. 91 st. 1 tač. d without a full stop; čl. 45 st. 4 'roditelja/ skrbnika'.

## 7. Coverage

Every entry of the act was read in full: 110 entries (čl. 1–107, 65a, 79a, 95a), none empty. I also read the whole
framework law (čl. 1–61); secondary-law čl. 52, 87 and 88; Zakon o radu čl. 1, 22, 32–35, 94, 96 and 97; and ZUP čl. 1, 2
and 227.

Not readable in corpus:

- 11/24's own čl. 20–24 (transitional and final);
- the repealed Zakon o osnovnom školstvu (čl. 106);
- the ŽZH law on institutions (čl. 1 st. 4, čl. 90 st. 3, subsidiary);
- the laws on adult education (čl. 28), recognition (čl. 67 st. 2), educational inspection (čl. 101 st. 2) and national
  minorities (čl. 10 st. 1);
- the FBiH misdemeanour and courts laws (čl. 102 st. 4);
- the FBiH Criminal Code (čl. 77 st. 9–10);
- the cantonal constitution (čl. 20 st. 5);
- the Županijski pedagoški standard (čl. 5);
- the minister's and Government's rulebooks:
  - enrolment and deferral (čl. 44 st. 2);
  - assessment (čl. 62 st. 2, čl. 72 st. 3);
  - exams (čl. 68 st. 4, čl. 70 st. 4);
  - pedagogical measures (čl. 71 st. 5);
  - board member conditions (čl. 93 st. 6);
  - director rating (čl. 91 st. 10);
  - textbooks (čl. 41 st. 2);
  - the other implementing acts of čl. 103.

Ambiguous provisions the candidates or drops rest on:

- čl. 68 st. 5 (whether limited to grades VI–IX by context: C2);
- čl. 34 st. 1 'bez obzira na utvrđene ocjene' (express clause or not: C2);
- framework čl. 12 st. 2 'pohađanje' / 'izuzet' (C3);
- čl. 91 st. 7 'vršitelj dužnosti' vs framework 'direktor' (C6);
- 'iz reda lokalne zajednice' and MH-489's reading for a board with an extra group (C7);
- čl. 102 tač. f (three readings);
- čl. 78 st. 1 and 4 (the time clause; 'bez tjednih obveza' full or partial);
- čl. 1 st. 2 'javne ustanove' (private schools included or not);
- čl. 44 st. 1 with čl. 45 st. 1 (the 'propisani rok' is in an unread rulebook: C1 doubt 1).

## Parent session's decisions (MH-212)

Every proposed candidate was reread against the articles (show.py) before it was recorded.

| Reader's | Decision | Reason |
|---|---|---|
| C1 start age | **BIH-0781** (duty_conflict, high) | As read; the BIH-0289 cut-off reading. |
| C2 grades I–V with three or more failing grades | **dropped** | čl. 34 st. 1 says the pupils of the first five grades move up 'bez obzira na utvrđene ocjene': express words that set the grades aside for exactly the condition čl. 68 st. 5 tač. a tests, the carve-out BIH-0698's own reasoning names as missing in ZDK. Read with čl. 68 as a whole (heading 'Popravni ispit', st. 1 limited to grades VI–IX, st. 5 tač. b–c presupposing the exam grades I–V do not take), st. 5 tač. a is the complement of st. 1 for grades VI–IX. The situations do not overlap once the articles are read in full. |
| C2b pupil with difficulties | **dropped** | čl. 69 'ne ponavlja razred' is the express carve-out (BIH-0698 reasoning); its heading limits it to pupils on an adapted programme. |
| C3 disciplinary transfer | **BIH-0782** (permission_conflict, medium) | As read, the BIH-0728 shape. |
| C4 catchment area | **BIH-0783** (permission_conflict, low) | As read, the BIH-0298 shape. |
| C5 religious education | **BIH-0784** (permission_conflict, low) | As read, the BIH-0555 twin. |
| C6 acting director by the minister | **dropped** | Framework čl. 52 st. 1 names the 'direktor'; the acting director is an interim office the act keeps apart (čl. 91 st. 13 'ravnatelja, odnosno vršitelja dužnosti ravnatelja'), and the framework says nothing on interim heads. Earlier stages passed over interim appointments too. |
| C7 board without a local-community seat | **BIH-0785** (duty_conflict, medium) | As read, on MH-489's reading (every group represented); the secondary twin is BIH-0787. |
| Secondary reader's E twin (čl. 91 st. 7, competition three months before the end of a shorter acting term) | **dropped** | The third sentence ('nakon isteka roka od šest mjeseci od imenovanja') shows the act takes the term as six months, and nothing forbids the board to announce a director's competition before the vacancy, so the 'what the legal order makes possible' part of an impossible duty cannot be quoted. |
| čl. 102 tač. f limb (dead on one reading) | not recorded | The item is live through its other limb; a reading-dependent limb is not a dead rule. |

Tool groups: the progression rules (čl. 34, 68, 69) are not read by `run.py`: 'tri ili više zaključnih ocjena nedovoljan (1)' puts 'zaključnih' between the count and the unit words, and 'iz najviše dva nastavna predmeta' counts subjects, not a counted unit; recorded `unsupported` and read by hand (above). The acting director's terms (čl. 91 st. 7) and the weekly load (čl. 32 st. 1 with čl. 31 st. 2) bound an outcome (a term, hours) that the grid takes only in KM: `unsupported`, read here.
