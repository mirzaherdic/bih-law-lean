# MH-230: Kanton 10 / Hercegbosanska županija, Zakon o osnovnom školstvu: reading and leads

Act: `corpus/canton-10/zakon-o-osnovnom-skolstvu` ("Zakon o osnovnom školstvu", Narodne novine Hercegbosanske županije
12/04, with the Zakon o izmjenama i dopunama 12/08 applied by `scripts/corpus/amend.py`; not an official consolidation; 100
entries, čl. 1–100; 411 norms). Published 31 December 2004 (masthead, meta.json). In force on the day of publication (čl.
100), so 31 December 2004, with 'odredbe koje se odnose na učenike' applied 'od školske 2004/2005. godine'. 12/08 has been
in force since 16 December 2008 (the norms' conditions, MH-229). Paragraphs are not numbered in the text: `st. P` is the
P-th paragraph (meta.json `paragraphs_by_position`). The law was first enacted by the High Representative in 7/04; the
corpus text is the Assembly's 12/04 text, and 7/04 is not in force here (`corpus/notes/canton-10.md`). These are the
reader's notes for the parent session. Nothing here is recorded in `findings/findings.json`, and no screening record or
schedule was written.

## 1. Read in full

- **The method**: `docs/method.md`; `docs/method/candidates.md`, `conflicts.md`, `findings.md`, `defects.md`; the
  counted-units part of `docs/method/discovery.md` (for the schedule shapes); `corpus/conventions/education.md` (whole, in
  particular the MH-229 paragraph on this canton); `corpus/notes/canton-10.md`; the act's meta.json notes (printing slips,
  the 7/04 → 12/04 readings, the 12/08 edit list).
- **Models and earlier readers**: `documentation/leads/mh-212-zzh-primary.md` (sections 1–7 and the parent's decisions);
  the parent's decisions of `mh-176-zdk-primary.md`; `mh-158-zp-primary.md` in full. The ŽP law of MH-158 is the same
  template as this act (many articles word for word, one article number apart), so its dispositions were checked one by
  one against the Kanton 10 text (section 4).
- **The 12/08 edit list** `scripts/corpus/amendments/canton-10-zakon-o-osnovnom-skolstvu.json`, to see which provisions are
  2004 text and which 2008 text: 12/08 wrote čl. 2, čl. 5 st. 1, čl. 23 st. 2–3, čl. 34 st. 2, čl. 41 st. 1, 4, 5 (and
  deleted the former st. 5), čl. 44 (whole), čl. 45 st. 1, čl. 50 st. 1, 2 (second sentence), 5, čl. 58 st. 4–5, čl. 72,
  čl. 81 st. 1–2, čl. 82, čl. 84 st. 1, 4, 5, and words of čl. 3, 24, 36, 46, 88. Every quote below comes from `show.py`
  output of the corpus text, not from the edit list.
- **The act, every entry.** Scope and general articles first (čl. 1–7), then the penal, transitional and final articles
  (čl. 95–100), then čl. 8–94 in order (`show.py articles … --from 1 --to 100`, three pages).
- **State framework law, every article**: Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini, Službeni
  glasnik BiH 18/03 (published 1 July 2003, in force on publication, čl. 61), čl. 1–61. Binding clauses: čl. 1 st. 16
  ('obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom'), st. 17 ('Principi i standardi utvrđeni
  ovim zakonom i na osnovu ovog zakona ne mogu se smanjivati'). Harmonisation: čl. 59 st. 3 ('uskladit će se s odredbama
  ovog zakona, najkasnije u roku od šest mjeseci po stupanju na snagu ovog zakona', so by early January 2004: both 7/04 and
  12/04 came later and were meant to implement it). The Kanton 10 act names the framework itself: čl. 4 ('Okvirnog zakona
  o osnovnom i srednjem obrazovanju u Bosni i Hercegovini ("Službeni glasnik BiH", broj: 18/03), (u daljem tekstu: Okvirni
  zakon)'), čl. 5 st. 6 (čl. 10), čl. 21 st. 1, 2, 6 (čl. 42, 43, 46–48), čl. 24 st. 5.
- **Kanton 10 secondary law** (`corpus/canton-10/zakon-o-srednjem-skolstvu`), where the two meet: the acting director
  (čl. 63 st. 2–3, čl. 66 st. 2–3), director's conditions (čl. 64 st. 1), teachers' conditions and trainees (čl. 96 st. 3,
  čl. 99 st. 3, čl. 101), negative ratings (čl. 104 st. 4, 6, 7), medical examinations (čl. 106), and the enrolment rules
  that use primary-school success (čl. 17 st. 3, čl. 32 st. 3, čl. 76 st. 1). Neither law has rules on moving staff
  between schools; no pupil-transfer rule crosses from one law to the other.
- **Existing findings read** (titles, kind, scope, status; norms or explanations where shown): BIH-0258, 0289, 0551
  (explanation in full), 0658, 0697, 0726, 0781, 0819 (start age); BIH-0290, 0552, 0727, 0821 (deferral); BIH-0820
  (earlier start); BIH-0298, 0659, 0783, 0822 (catchment area); BIH-0728, 0782 (norms), 0823 (disciplinary transfer);
  BIH-0555 (norms), 0784, 0789 (religious education); BIH-0259 (rejected), 0785, 0787, 0825 (board); BIH-0554 (norms and
  explanation), 0698 (progression); BIH-0553, 0292 (director); BIH-0556, 0557 (deadlines past at entry into force);
  BIH-0352, 0824 (foreign pupils); BIH-0382, 0827 (appeal deadlines for measures); BIH-0828 (KS prevodnica).
- **Jurisdiction label.** No finding cites a Kanton 10 act yet. `scripts/check_findings.py` maps a norm's jurisdiction to
  its corpus directory by replacing ':' with '-' (`canton:Sarajevo` → `corpus/canton-sarajevo`), so this act needs
  **`canton:10`**. But the schema's `JURISDICTIONS` regex (`check_findings.py` line 63,
  `canton:[A-Za-zČĆŽŠĐčćžšđ -]+`) admits no digit, so `canton:10` fails the check today: the parent must widen the regex
  (or choose another mapping) before recording. Act string "Zakon o osnovnom školstvu" (shared with ŽP's act, but the
  check keys acts by directory and title, so no clash); gazette "Narodne novine Hercegbosanske županije 12/04, 12/08";
  URL: meta.json's first source (the Ministry's file of 12/04), and its third (NN_12_2008.pdf) for provisions 12/08 wrote.
  Framework: "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini", "Službeni glasnik BiH 18/03",
  jurisdiction `state`, the aposo.gov.ba URL BIH-0781 uses.
- **Tool runs** (outputs in section 5): `definitions.py`, `triage.py`, `reading_leads.py --text`, `coverage.py`.

## 2. Proposed candidates

Four, two of them weak. Every quote was copied from `show.py article` output (whitespace aside) and each citation resolves
with `show.py article <dir> "<citation>"`.

### C1. Disciplinary transfer to another school (čl. 58 st. 2, 5) vs compulsory attendance of the catchment-area school (framework čl. 12)

Title: *Moving a pupil of compulsory school age to another school: attending the particular school is compulsory, an
exemption only as the framework law provides, by the competent ministry on the parents' request in exceptional cases
(Okvirni zakon o osnovnom i srednjem obrazovanju čl. 12 st. 1–3) vs Kanton 10 lets the school impose 'premještaj u drugu
školu' as a pedagogical-disciplinary measure in any grade, the Ministry deciding the appeal finally and designating a school
that must take the pupil (Zakon o osnovnom školstvu čl. 58 st. 2, 5, 6)*.

- Kind: `permission_conflict`. Scope: `entity_vs_state`. Severity: **medium**.
- Shape: BIH-0728 (BPK), BIH-0782 (ŽZH), BIH-0823 (KS), all candidates. Kanton 10 differs: the measure reaches every grade
  (BPK VI–IX, KS V–IX); the target school has no territorial limit in the law (ŽZH: same local unit; KS: nearest school in
  the municipality or canton); and the Ministry, which is the 'nadležno ministarstvo' of framework čl. 12 st. 3, takes part,
  but only on an appeal against the measure.

Norms:

1. Okvirni zakon, čl. 12 st. 1: "Svi učenici u dobi obaveznog pohađanja nastave upisuju se u školu u upisnom području u
   kojem su nastanjeni."
2. Okvirni zakon, čl. 12 st. 2: "Pohađanje određene škole je obavezno, osim ako učenik ne pohađa privatnu školu ili je
   izuzet od pohađanja škole kao što je to predviđeno ovim zakonom."
3. Okvirni zakon, čl. 12 st. 3: "Na zahtjev roditelja djeteta, nadležno ministarstvo može, u iznimnim slučajevima, dijete
   izuzeti od obaveze pohađanja određene škole iz ovog člana, ako je to potrebno da bi se zaštitila prava djeteta i ako se
   nađe da je to najbolje u interesu djeteta."
4. K10, čl. 58 st. 2: "Zbog neprimjerenog ponašanja učeniku se mogu izricati pedagoško-stegovne mjere: opomena, ukor,
   strogi ukor i premještaj u drugu školu."
5. K10, čl. 58 st. 5: "Protiv izrečene mjere premještaja u drugu školu nezadovoljna stranka ima pravo žalbe Ministarstvu.
   Ministarstvo odluku može izmijeniti ili potvrditi. U slučaju kada Ministarstvo potvrdi mjeru premještaja, odredit će
   školu u koju se učenik premješta, a ta škola mora primiti učenika." (first sentence as 12/08 worded it)
6. K10, čl. 58 st. 6: "Odluka Ministarstva po žalbi je konačna."
7. Binding: Okvirni zakon čl. 1 st. 16 (the quote BIH-0781 uses: "Organi vlasti nadležni za organiziranje obrazovnog
   sistema u Brčko Distriktu BiH, Republici Srpskoj, Federaciji BiH i kantonima, u skladu sa ustavom (u daljem tekstu:
   nadležne obrazovne vlasti) … obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom").
8. Context. K10 čl. 14 st. 2: the network decision fixes "upisna područja iz kojih su učenici dužni pohađati školu". čl. 42
   st. 2 (enrolment in the area school), st. 4–5 (out-of-area enrolment 'U iznimnim okolnostima, na traženje roditelja',
   decided by the Ministry). čl. 58 st. 3: "Ni u kojem slučaju učeniku osnovne škole se ne može izreći mjera isključenja iz
   škole. Uvjete, način i postupak … te izricanje pedagoških mjera uređuje škola statutom." čl. 87 st. 3 (the teachers'
   council "razmatra odgojno disciplinske mjere i donosi odgovarajuće odluke"); čl. 88 st. 3 (the class council "predlaže
   disciplinske mjere").

Draft explanation.

- **Who is bound.** The school (its teachers' council, čl. 87 st. 3, under the statute, čl. 58 st. 3), which imposes the
  measure; the Ministry, which decides the appeal and designates the school (čl. 58 st. 5); the designated school, which
  must take the pupil.
- **Witness.** A seventh-grader of public school A in Livno, living in A's catchment area, assaults another pupil. The
  teachers' council imposes 'premještaj u drugu školu' (čl. 58 st. 2). (a) The parents do not appeal: the measure takes
  effect with no part for the Ministry. (b) The parents appeal: the Ministry confirms and designates school B in
  Tomislavgrad, outside the pupil's catchment area; B must take him; the decision is final (st. 5, 6).
  - Kanton 10 allows (in (b), orders) the pupil's attendance at B and his removal from A.
  - The framework makes attendance at A compulsory. Its only departures are a private school or the competent ministry's
    exemption, which needs the parents' request, an exceptional case, and the protection of the child's rights. In (a) the
    ministry does not act at all. In (b) it acts, but on the parents' appeal against the move, not their request for it,
    and to sanction the pupil, not to protect his rights.
  - Kanton 10 allows what the framework forbids.
- **Controls.** A warning or reprimand (st. 2): no collision. A move on the parents' own request: čl. 42 st. 4–5 (section 4).
- **Within Kanton 10.** čl. 58 is the special rule against čl. 42 st. 2–5 (catchment area); settled inside the act.
- **Priority and binding.** Two legal orders; neither the special nor the later with respect to the other; neither defers.
  Whether the State can bind the cantons in education is left open, as in BIH-0553 and BIH-0555; the framework binds on its
  own words (čl. 1 st. 16, čl. 59 st. 3), and this act names it (čl. 4, čl. 21).

Doubts (as BIH-0728 and BIH-0782):

1. Framework čl. 12 may be read as a rule on enrolment and free movement (čl. 11) that leaves school discipline to cantonal
   law (čl. 38, 50, 55 st. 2). Against it: st. 2 speaks of attendance and closes the exceptions with 'kao što je to
   predviđeno ovim zakonom'.
2. Whether a disciplinary transfer is an 'izuzeće' from attending the school at all.
3. In case (b) the deciding body is the framework's 'nadležno ministarstvo'; a reader may take its final decision as close
   enough. The request and purpose conditions of st. 3 still fail.
4. Grounds and procedure are in each school's statute (čl. 58 st. 3), not in corpus.

### C2. Religious education: withdrawal only on a request at the start of the school year (čl. 26 st. 4) vs attendance only while it accords with convictions (framework čl. 9 st. 2)

Title: *Leaving religious education during the school year: pupils attend religious classes only if they accord with their
or their parents' convictions (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 9 st. 2) vs in Kanton 10 a chosen
religious education is a compulsory subject until the end of primary school, unless the parent asks at the start of the
school year to stop (Zakon o osnovnom školstvu čl. 26 st. 4)*.

- Kind: `permission_conflict`. Scope: `entity_vs_state`. Severity: **low**.
- Shape: BIH-0555 (ŽP, certified), BIH-0784 (ŽZH), BIH-0789 (ŽZH secondary). The words are near those of ŽP čl. 24 st. 2,
  without the change of kind of religious education ('na početku školske godine zatraži prestanak pohađanja').

Norms:

1. Okvirni zakon, čl. 9 st. 2: "Imajući na umu različitost ubjeđenja/vjerovanja u BiH, učenici će pohađati časove
   vjeronauke samo ako su u skladu s njihovim ubjeđenjem ili ubjeđenjima njihovih roditelja."
2. K10, čl. 26 st. 4: "Za učenike čiji su roditelji, odnosno staratelji izabrali vjeronauk, nastava tog vjeronauka postaje
   obvezan predmet do kraja osnovnog. obrazovanja, osim ako roditelj ili staratelj na početku školske godine zatraži
   prestanak pohađanja nastave vjeronauka." (the stray full stop 'osnovnog.' is printed so, meta.json)
3. Context. K10 čl. 26 st. 2: "Učenici pohađaju nastavu vjeronauka u skladu sa svojim vjerskim uvjerenjem i vjerskim
   uvjerenjem svojih roditelja ili skrbnika. Pri upisu učenika u osnovnu školu, roditelji ili skrbnici mogu svoje dijete
   izuzeti od pohađanja vjeronauka, poštujući načelo slobode savjesti i vjere." čl. 26 st. 3 (alternative activity), st. 5
   (no discrimination). čl. 21 st. 5 ("Izborni predmeti obvezni su za sve učenike koji se za njih opredijele"). čl. 42 st.
   1 and čl. 95 st. 2 (regular attendance; fine). Framework čl. 9 st. 4, čl. 1 st. 16.

Draft explanation.

- **Witness** (as BIH-0555). Parents in Drvar chose religious education at enrolment. In November of the third grade the
  parents and the child tell the school that the classes no longer accord with their convictions, and ask that the child
  stop.
  - Kanton 10: the subject stays compulsory until the start of the next school year (st. 4); the exemption of st. 2 is
    given only 'Pri upisu'.
  - Framework: the child may stop now. Read as BIH-0555 reads it: the framework grants the permission not to attend; the
    conviction is an open term, determined by the declaration.
- **Controls.** A request at the start of the year, or classes that still accord with the convictions: no collision.
- **Note.** St. 2's first sentence restates the framework's principle inside the act. A reader might frame the pair
  `intra_act` (st. 2 first sentence vs st. 4); but that sentence is worded as a description, and st. 4, the later and more
  detailed paragraph of the same article, governs the chosen subject. The framework pair is the stronger frame.
- **Priority.** As C1.

Doubts: as BIH-0555 (the 'samo ako' reading; the conviction as an open term).

### C3 (weak). Earlier or deferred start without the framework's one-year limit (čl. 41 st. 4)

Title: *Deferring (or advancing) the start of compulsory education by more than a year: compulsory education begins in
the calendar year in which the child turns six by 1 April, and the competent authorities may allow 'jednu godinu' of
earlier or deferred start (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 16 st. 2, 4) vs the Ministry of Kanton 10
may allow 'raniji ili odgođeni početak obveznog obrazovanja' with no limit of length (Zakon o osnovnom školstvu čl. 41 st.
4)*.

- Kind: `permission_conflict`. Scope: `entity_vs_state`. Severity: **low**.
- Shape: BIH-0727 (BPK, candidate), where the canton says 'двије године' expressly. Kanton 10 does not say two years; it
  copies the framework's paragraph (body, initiative, consultation, best interest) without 'jednu godinu'. The
  paragraph is 12/08's text.

Norms:

1. Okvirni zakon, čl. 16 st. 2: "Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava
   šest godina života"
2. Okvirni zakon, čl. 16 st. 4: "Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja i uz konsultacije s
   drugim stručnim i nadležnim institucijama, mogu dozvoliti jednu godinu ranijeg ili odgođenog početka obaveznog
   obrazovanja, ukoliko je to u najboljem interesu djeteta."
3. K10, čl. 41 st. 4: "Ministarstvo može, na inicijativu ili uz suglasnost roditelja, staratelja, i usvojitelja (u daljnjem
   tekstu: roditelji) i uz konzultacije s drugim stručnim i nadležnim institucijama, dozvoliti raniji ili odgođeni početak
   obveznog obrazovanja, ukoliko je to u najboljem interesu djece."
4. Context. K10 čl. 41 st. 1 ("U prvi razred osnovne škole upisuju se djeca s navršenih šest godina života."), st. 5
   ("Dobnu granicu upisa utvrdit će Ministarstvo posebnim aktom."), čl. 5 st. 2 ("u pravilu od šest do petnaest godina
   života"), čl. 55 st. 2 (children with serious difficulties in special institutions). Framework čl. 1 st. 16.

Draft explanation.

- **Witness.** A child born on 10 January 2020 in Glamoč, with a developmental delay; compulsory education begins in 2026
  under framework st. 2. The parents ask that the start be deferred to 2028. The Ministry, after consulting the
  psychophysical commission (čl. 41 st. 2) and a paediatric clinic, finds it in the child's best interest and allows a start
  in 2028.
  - Kanton 10 st. 4 permits it: the permission has no limit of length.
  - Framework st. 4 permits one year only; a 2028 start breaches st. 2 with no exception.
- **Controls.** A one-year deferral, or a start one year earlier: both permit. The body, the parents' role and the best
  interest test agree (unlike BIH-0290, 0552, 0821).

Doubts (why it is weak):

1. St. 4 is the framework's paragraph with two words left out. A reader who interprets the cantonal law in harmony with the
   framework it implements (čl. 4, čl. 21 name it) reads the one-year limit in. The collision is in the literal scope of
   the permission only.
2. A one-year deferral granted twice, in two successive years: the framework's 'jednu godinu' is relative to st. 2 (as
   BIH-0727 reads it), so the second grant is the same witness.
3. The Ministry's act on the age limit (st. 5) is not in corpus and may bound deferrals.

### C4 (weakest). General success of a first-grader: required, but defined only by a mean of numerical grades (čl. 47 with čl. 45 st. 1)

Title: *General success of a first-grader: at the end of the teaching year the class teacher must set the general success
of pupils of grades I–IV as one of five values, each defined by the mean of the pupil's grades or by a 'nedovoljan (1)'
grade, while first-graders are graded only descriptively (Zakon o osnovnom školstvu čl. 45 st. 1, 3, čl. 47 st. 1–4)*.

- Kind: `impossible_duty`. Scope: `intra_act`. Severity: **low**.
- Shape: no earlier finding. MH-158 (ŽP čl. 49) and MH-176 read general success only for the bands' holes and the
  nedovoljan pupil; nobody read it for a descriptively graded grade.

Norms (all K10):

1. čl. 47 st. 4: "Opći uspjeh učenika od petog do devetog razreda utvrđuje, na prijedlog razrednika, razredno vijeće.
   Opći uspjeh učenika od prvog do četvrtog razreda utvrđuje razredni učitelj." (the duty; it names the first grade)
2. čl. 47 st. 1: "Učeniku koji je ocijenjen iz svih nastavnih predmeta utvrđuje se opći uspjeh. Opći uspjeh utvrđuje se
   kao: odličan, vrlo dobar, dobar, dovoljan i nedovoljan."
3. čl. 47 st. 2 tač. a (and b–d alike): "Učenik koji nema negativnih ocjena, postigao je opći uspjeh: … a) odličan- ako
   ima srednju ocjenu najmanje 4,50" (b '3,50 do 4,49', c '2,50 do 3,49', d '2 do 2,49')
4. čl. 47 st. 3: "Srednja ocjena utvrđuje se kao aritmetička sredina pozitivnih ocjena iz svakog nastavnog predmeta.
   Učenik ima nedovoljan uspjeh ako ima barem jednu ocjenu nedovoljan (1)"
5. čl. 45 st. 1: "Ocjene iz nastavnog predmeta utvrđuju opisno u prvom razredu, a brojčano od drugog polugodišta II.
   razreda do IX. razreda." (as 12/08 replaced the paragraph)
6. čl. 45 st. 3: "Na kraju nastavne godine utvrđuje se opći uspjeh učenika."
7. Context. čl. 46 ("Brojčana ocjena učenika … odličan (5), vrlo dobar (4), dobar (3), dovoljan (2) i nedovoljan (1)";
   'Brojčana' added by 12/08); čl. 53 st. 3 (pupils of class teaching: "u učeničkoj knjižici evidentira se i uspjeh na kraju
   nastavne godine"); čl. 50 st. 2 second sentence (12/08: "Učenik prvog razreda ne može ponavljati razred."); čl. 45 st. 5
   ("Način ocjenjivanja i praćenja učenika propisuje Ministarstvo.").

Draft explanation.

- **Who is bound.** The class teacher (razredni učitelj) of a first-grade class (čl. 47 st. 4).
- **Witness.** A first-grader in Kupres at the end of the 2025/26 teaching year, with descriptive grades in every subject
  (čl. 45 st. 1). The general success must be set (čl. 45 st. 3, čl. 47 st. 1, 4) as one of five values (st. 1).
  - 'nedovoljan' needs at least one 'nedovoljan (1)' (st. 3): a descriptive grade is none.
  - The pupil has no negative grade, so st. 2 governs: each of the other four values needs a 'srednja ocjena', which st. 3
    defines as the arithmetic mean of positive grades. Descriptive grades have no arithmetic mean.
  - No value meets its condition, so no conduct of the teacher complies.
- **Controls.** A second-grader: numerical grades from the second half-year (čl. 45 st. 1), so the year-end mean exists. A
  first-grader before 12/08: the 2004 text of čl. 45 st. 1 is not in corpus, so whether 12/08 caused this is unknown.

Doubts (why it is the weakest):

1. **Reconciling reading.** St. 2–3 speak of numerical grades (čl. 46 'Brojčana ocjena'). Read so, they do not apply to a
   descriptively graded pupil, and the class teacher sets a first-grader's general success by judgement among the five
   values, or descriptively under the Ministry's rules (čl. 45 st. 5). This is how practice runs. The doubt is whether st.
   2 ('Učenik koji nema negativnih ocjena') reaches a pupil with descriptive grades. Its words do.
2. 'ocijenjen iz svih nastavnih predmeta' (st. 1) may mean numerically graded; then st. 1 does not reach the first grade.
   But st. 4 names the first grade, and čl. 45 st. 3 speaks of every pupil.
3. The Ministry's assessment rules (čl. 45 st. 5) are not in corpus. They cannot change the law's five values but may say
   how the class teacher chooses.
4. The defect has little practical effect: a first-grader cannot repeat (čl. 50 st. 2), and secondary enrolment uses the
   last four grades only (secondary law čl. 17 st. 3, čl. 32 st. 3).

## 3. Tool leads, each dispositioned

No earlier leads file exists for this act: MH-229 (ingest) left none, and `findings/lint.json` has no entry for it. These
are the tool outputs' leads.

| Lead | Tool | Disposition | Reason |
|---|---|---|---|
| čl. 12 st. 2 'domaće i strane pravne i fizičke osobe' | `reading_leads.py` exclusive_and | dropped | A list of founders, not conditions joined: any domestic or foreign, legal or natural person (with the Ministry's prior consent). Not a dead rule. |
| čl. 96, 97, 98 (deadlines from entry into force) | `reading_leads.py` event_deadlines / temporal | dropped | 2004 text, counted from 31 December 2004: two years (čl. 96 st. 1, to 31 December 2006), six months (čl. 97; čl. 98 st. 1 'od dana objave', to 30 June 2005), one month (čl. 98 st. 2, to 31 January 2005). Meetable when enacted; spent. 12/08 inserted no deadline counted from entry into force, so the BIH-0556 shape is absent. |
| čl. 20, 28, 99, 100 | `reading_leads.py` temporal | read | čl. 99 repeals the 4/98 law (not in corpus); čl. 28 st. 2 refers to the recognition law (not in corpus); čl. 100's application of pupil provisions from 2004/05: section 5, temporal_scope. |
| čl. 84 (composition) | `triage.py` joint_compliance | dropped (section 4) | A 2-1-1-1 board meeting st. 2, st. 4 and framework čl. 51 st. 3 exists. |
| čl. 5/age, čl. 27/period, čl. 37/period, čl. 81/period | `triage.py` groups, none eligible | read (section 5) | Single provisions; triage did not see the progression counts (čl. 50, 51), which count subjects. |
| D001 'Dijete' (čl. 5 st. 4), D002 'redovitom nastavom ne smatraju se' (čl. 37 st. 3); 7 aliases | `definitions.py` | no defect (section 5) | No circle, no pair. |

## 4. Considered and dropped

**Twins of earlier shapes checked against the Kanton 10 text on its own terms:**

- **Start age (BIH-0289, 0551, 0697, 0781 shape): not proposed.** K10 čl. 41 st. 1 (12/08): "U prvi razred osnovne škole
  upisuju se djeca s navršenih šest godina života."; st. 5 (12/08): "Dobnu granicu upisa utvrdit će Ministarstvo posebnim
  aktom."; čl. 42 st. 1: "Roditelji, odnosno staratelji, dužni su u propisanom roku upisati dijete u osnovnu školu"; čl. 95
  st. 2 (fine up to 500 KM); čl. 39 st. 1 ("Školska godina počinje 1. rujna"). Unlike ŽP čl. 40 st. 1 (BIH-0551: 'koja će do
  polaska u prvi razred imati punih šest (6) godina', with st. 5 confirming 31 August) and ŽZH (BIH-0781: 'do 31. kolovoza
  tekuće godine'), Kanton 10 fixes no date at which the six years are reckoned and leaves the 'dobna granica' to a Ministry
  act that is not in corpus. Read as a minimum age (only children who have completed six are enrolled), st. 1 is met by
  the framework's rule: every child the framework starts in year Y is six by 1 September of Y. Read as 'every child six by
  1 September is enrolled that year', it would be the BIH-0551 twin (witness: born 15 May 2020, high severity). But st. 5
  delegates exactly the cut-off, so the collision, if any, sits in the unread Ministry act. A candidate only if the parent
  takes the second reading; I do not.
- **Deferral without the parents (BIH-0290, 0552, 0821 shape): absent.** čl. 41 st. 4: the Ministry, on the parents'
  initiative or with their consent, in the child's best interest. Only the missing one-year limit is proposed (C3).
- **Catchment area (BIH-0298, 0659, 0783 shape): not proposed.** čl. 42 st. 4: "U iznimnim okolnostima, na traženje
  roditelja ili staratelja, učeniku se može dozvoliti prvi upis ili kasniji prelazak u drugu školu koja ne obuhvaća upisno
  područje na kojem učenik živi."; st. 5: "Odluku o zahtjevu za promjenom upisa donosi Ministarstvo." The deciding body
  (the cantonal Ministry), the request and the exceptional case match framework čl. 12 st. 3. Only the framework's tests
  ('potrebno da bi se zaštitila prava djeteta', 'najbolje u interesu djeteta') are not repeated. The Ministry can meet both
  laws by applying them. The cantonal permission forces no grant. MH-158 judged ŽP's identical čl. 41 st. 3 to agree with
  the framework. BIH-0659 (TK) was recorded because TK widened the test expressly (the parents' workplace); Kanton 10 only
  omits it. The parent may weigh a low permission_conflict resting on two open terms the Ministry determines
  (the case is one of 'iznimnim okolnostima', but leaving the area school is not 'potrebno da bi se zaštitila prava
  djeteta').
- **Board composition (BIH-0785, 0787, 0825 shape): not proposed.** čl. 84 st. 1 ("Školski odbor broji 5 članova"), st. 2
  (2004: "Članovi Školskog odbora biraju se iz reda učitelja i stručnih suradnika, osnivača i članova lokalne zajednice i
  roditelja, sukladno propisanoj proceduri, a po načelu ravnopravne zastupljenosti predstavnika navedenih struktura."), st.
  4 (12/08: "Dva člana školskog odbora biraju se iz reda učitelja i stručnih suradnika, dva člana bira osnivač po proceduri
  koja je predviđena zakonskim propisima, a jednog člana biraju roditelji iz reda roditelja učenika"), st. 5 (12/08: "Član
  školskog odbora iz reda osnivača bira se temeljem javnog natječaja kojeg raspisuje osnivač."). Unlike ŽZH čl. 93 st. 3,
  the founder's two seats are not tied to the founder's ranks: st. 4 says who elects them, not from where, and st. 5 speaks
  of one member 'iz reda osnivača'. A board of 2 staff, one founder's representative and one local-community member (both
  elected by the founder through its competition), and 1 parent meets st. 2, st. 4 and framework čl. 51 st. 3 on MH-489's
  reading (the 2-1-1-1 split BIH-0259's rejection accepted). Joint compliance holds, as MH-158 found for ŽP's identical
  čl. 83. Nor is st. 2 against st. 4 inside the act (same reason).
- **Progression (BIH-0554, 0698 shape): absent.** čl. 50 st. 1: "Iznimno od odredbe članka 46. ovog Zakona u viši razred
  mogu prijeći i učenici od I. do V. razreda. koji na kraju nastavne godine iz najviše jednog nastavnog predmeta imaju
  ocjenu nedovoljan (1)." (12/08 widened I–IV to I–V). čl. 51 st. 1: "Učenici predmetne nastave koji na kraju nastavne
  godine imaju ocjenu nedovoljan (1) iz najviše dva nastavna predmeta upućuju se na popravni ispit." čl. 34 st. 2 (12/08):
  "Za učenike od I. do V. razreda nastava se organizira kao razredna, a za učenike od VI. do IX. razreda kao predmetna."
  So the remedial exam is for grades VI–IX only, and the fifth grade, where ŽP's čl. 52/53 crossed (BIH-0554), falls only
  under čl. 50. No paragraph makes three or more failing grades a ground of repetition (the BIH-0698 partner), so no
  crossing.
- **Religious education (BIH-0555)**: proposed (C2). **Disciplinary transfer (BIH-0728)**: proposed (C1).
- **Director (BIH-0553, 0292).** The board appoints and dismisses with the consent of the founder and the Ministry (čl. 81
  st. 3, čl. 79 st. 2); consent is procedure, as BIH-0553 treats it. The minister appoints only an **acting director** for
  up to a year (čl. 82; čl. 83 st. 2 after the Ministry's early dismissal, čl. 83 st. 1). Dropped as the MH-212 parent
  dropped ŽZH's C6: framework čl. 52 st. 1 names the 'direktor', the acting director is an interim office (čl. 83 st. 3),
  and the framework says nothing on interim heads or dismissal. The secondary law has the same (čl. 63 st. 2, čl. 66 st. 2).

**Other pairs read and dropped:**

- **Progression inside the act.**
  - čl. 50 st. 2 first sentence ("Učenik ne može prijeći dva puta u viši razred ako ima ocjenu nedovoljan (1) iz istog
    predmeta.") vs st. 5 ("Učenici od I. do V. razreda s teškoćama u razvoju ne ponavljaju razred, nego prelaze u viši
    razred, i nastavljaju sa svladavanjem prilagođenog programa"): the conditions cross (a pupil with developmental
    difficulties in grades I–V who failed the same subject the year before). St. 5 negates repetition in express words,
    the carve-out the MH-212 parent applied to ŽZH's C2b. Settled.
  - čl. 50 st. 5 second limb ("a od VI. do IX. razreda mogu ponavljati razred ako nisu, po mišljenju defektologa, drugih
    stručnih suradnika i razrednog vijeća, svladali prilagođeni program") vs čl. 51 st. 2 ("Učenici koji ne pristupe
    polaganju popravnog ispita ili ne polože popravni ispit ponavljaju razred."). This needs an a contrario reading of
    'mogu … ako nisu' (a pupil who mastered the adapted programme may not repeat) and a pupil who fails a remedial exam
    yet has mastered the programme he is graded on. Situations hardly overlap. Not proposed.
  - Grades VI–IX with three or more failing grades, and grades I–V with two or more (or one, where the teachers' council
    does not promote): no paragraph states 'ponavlja'. But promotion needs all grades positive (čl. 48), and čl. 50 st. 1
    is written as the exception ('Iznimno'), so staying in the grade follows from the act's structure (as MH-158 read ŽP
    'a contrario'). Not a gap.
  - čl. 51 st. 3 ("Popravni ispit polaže se pred ispitnim povjerenstvom krajem kolovoza.") vs st. 5 ("Učenik završenog
    razreda koji na kraju nastavne godine ima ocjenu nedovoljan (1) iz jednog predmeta može polagati popravni ispit nakon
    proteka 15 dana od dana kada mu je priopćen opći uspjeh."): st. 5 permits an earlier sitting for its narrower class.
    The end of August also lies after the 15 days. Settled.
- **Prijevodnica.** čl. 44 st. 2 (12/08): "Osnovna škola iz koje učenik odlazi izdaje svjedodžbu prijevodnicu i ispisuje
  učenika u roku sedam dana od dana primitka obavijesti o upisu učenika u drugu osnovnu školu". Against čl. 95 st. 1 tač.
  6 (the director fined 'ako upiše učenika bez prevodnice, koju popunjava škola iz koje je došao') and čl. 42 st. 3 (the
  school of the new area 'dužna je upisati učenika'). It looks like the BIH-9003 shape, but as MH-158 found for ŽP's
  identical čl. 43 st. 2, the seven days are a latest date; nothing bars the old school from issuing the certificate
  earlier on the parents' request. No impossible duty. (KS BIH-0828 is a different pair.)
- **Transport, 4 km.** čl. 9 st. 3 (the municipal budget co-finances transport of pupils 'koji stanuju u naseljima udaljenim
  od škole najmanje 4 kilometra') vs čl. 43 ('Općina je dužna osigurati sredstva za sufinanciranje troškova prijevoza
  učenika za udaljenost veću od 4 kilometra'). They differ at exactly 4 km (≥ against >) and in the measure (the
  settlement's distance against the distance). At 4 km one duty requires funding and the other is silent. Both are met by
  funding. No collision; a threshold mismatch for the record of section 5.
- **čl. 42 st. 9 vs čl. 95 st. 3.** The director must file a misdemeanour report against a parent who does not enrol the
  child or see to attendance ('ravnatelj škole je dužan protiv jednog od njih podnijeti prekršajnu prijavu nadležnom sudu').
  The court decides the fine 'po prijavi prosvjetnog inspektora' (čl. 95 st. 3). Two reporters. The director's duty can be
  met; whether a court may act on it is misdemeanour law (FBiH, not in corpus). Not a conflict.
- **čl. 81 st. 2 (12/08)**, competition 'tri mjeseca prije isteka mandata ravnatelja škole'. After an early dismissal (čl.
  83 st. 1), or for a new school, there is no expiring mandate. The clause's own scope is regular succession; outside it,
  timing is simply unregulated (no gap: the competition itself is required). The MH-212 parent dropped ŽZH's similar E.
- **čl. 68 st. 3 vs čl. 69 st. 1–2.** A fixed-term job without competition 'pod uvjetom da rad ne traje dulje od 90 dana u
  tijeku godine', against 'Učitelji i stručni suradnici bez radnog iskustva zasnivaju radni odnos kao pripravnici' and
  'Pripravnički staž traje najdulje godinu dana, ali ne kraće od nastavne godine'. The traineeship is a period that may
  run over several jobs; the school may also hire by competition. Not proposed.
- **čl. 64 tač. 3** (teachers 'imaju položen stručni ispit') vs trainees (čl. 69): the trainee regime is the special rule
  (as the ZDK 'pripravnik' pair, MH-176). **čl. 36 st. 3** (in mountain combined classes 'mogu izvoditi i učitelji drugih
  predmeta, uz suglasnost Ministarstva') vs čl. 64 tač. 1: express special permission.
- **čl. 72 (12/08)** ('prestaje radni odnos sukladno zakonu o radu') vs the act's own termination grounds (čl. 69 st. 3, čl.
  71 st. 4, čl. 74 st. 3, 6, čl. 96 st. 2): the special grounds of this law; a general reference does not exclude them.
- **čl. 18 st. 6** (the Ministry adopts the act of abolition if the founder does not within 60 days). For a municipal
  school it may touch municipal self-government. The cantonal constitution and the FBiH law on local self-government are
  not in corpus; not a defect kind (as ŽZH čl. 20 st. 5, MH-212).
- **čl. 12 st. 2, čl. 15 st. 1** (any founder; a school only where the development programme finds a need) vs framework
  čl. 26 st. 1, čl. 30 (private schools): the framework defers to 'uslovima i kriterijima utvrđenim u propisima'.
- **čl. 27** (foreign nationals' right 'kada se može utemeljeno zaključiti da će takve osobe u Bosni i Hercegovini boraviti
  više od tri mjeseca') vs framework čl. 4: a condition on a right, no fee and no bar (unlike BIH-0352, 0824).
- **čl. 76 st. 1** (adults pay for adult primary education) vs framework čl. 16 st. 5 ('Besplatno osnovno obrazovanje
  osigurava se svoj djeci'): 'odrasli' are not children (čl. 5 st. 4: under 18). Whether a 16-year-old who has not finished
  school counts as 'odrasli' is unsaid; not proposed. (Čl. 75 and 76 were repealed by 1/17 čl. 41, applied in MH-882; the rule
  now stands in the adult education law čl. 33: BIH-1249.)
- **čl. 79 st. 2** (the board's competition for hiring 'uz prethodno pribavljenu suglasnost resornog ministarstva') vs
  framework čl. 41 st. 1 (hiring autonomy 'u skladu s važećim propisima'): the framework defers.
- **čl. 84 st. 3** ('Sastav Školskog odbora mora odražavati nacionalni sastav zajednice u kojoj škola djeluje') vs
  framework čl. 51 st. 4 ('nacionalnu strukturu … onako kako ona u datom trenutku izgleda u principu prema popisu
  stanovništva u BiH 1991. godine'). The reference populations differ: the community now against, in principle, the 1991
  census. That matters in this canton's return areas (Drvar, Glamoč, Bosansko Grahovo). Both are open measures on a board of
  five, so seat counts cannot be checked against them: unsupported (section 5), noted for the parent.
- **čl. 84 st. 4 vs st. 5** (the parents elect the parent member; the parents' council elects it) and **čl. 90 st. 2**
  (non-parents may sit on the parents' council) vs framework čl. 53 st. 1, 3 tač. f: the parents act through their council
  (čl. 90 st. 4 tač. e); the framework does not limit the council's members to parents.
- **čl. 85 st. 2** (the minister's commission has the board's powers 'osim prava na davanje prijedloga za imenovanje ili
  razrješenje ravnatelja', where the board appoints rather than proposes): a wording slip with no norm against it.
- **čl. 47 st. 4** (general success of grades V–IX by the class council, I–IV by the class teacher), 2004 text left after
  12/08 moved class teaching to grades I–V (čl. 34 st. 2, čl. 36, čl. 50): a fifth-grader's general success is set by the
  class council; no other provision says otherwise. An amendment leftover, no conflict.
- **čl. 6 st. 1** (nine-year schooling introduced from 2004/05 'po osiguranju uvjeta') vs framework čl. 16 st. 3 (conditions
  'najkasnije do juna 2004. godine'): spent.
- **čl. 45 st. 1** names no form of grading for the first half-year of grade II (descriptive in grade I, numerical 'od
  drugog polugodišta II. razreda'). The Ministry prescribes the manner of grading (st. 5): a power to decide is an outcome,
  so not a gap.

## 5. Techniques

- **semantic.** Every article was read against the others, against the whole framework law, and against the secondary law
  where the two meet.
  - Proposed: C1, C2, C3 (entity_vs_state).
  - Read and dropped: section 4.
  - `competence`: nothing recordable (čl. 18 st. 6; čl. 95 st. 2–3 name the 'nadležni sud', and the FBiH misdemeanour law is
    not in corpus).
- **finite_case**, enumerated by hand:
  - (i) Progression. Grade band (I / II–V class teaching / VI–VIII / IX, čl. 34 st. 2, čl. 45 st. 1) × failing grades (0 /
    1 / 2 / ≥3) × same subject failed the year before (yes/no) × developmental difficulties (yes/no) × remedial exam
    (passed / failed / not sat); čl. 48–51.
    - Cells with two outcomes: I–V × difficulties × same subject failed again (čl. 50 st. 2 vs st. 5): express carve-out,
      settled.
    - Holes: I–V with ≥2; VI–IX with ≥3: outcome by structure (section 4).
    - First grade: descriptive, cannot repeat (čl. 50 st. 2).
  - (ii) Pedagogical measures × imposing body × appeal (čl. 58 st. 2–6, čl. 87 st. 3, čl. 88 st. 3): one appeal body (the
    Ministry) for all. No appeal deadline in the act, and no clause applies the ZUP; not compared (unlike BIH-0382, 0827).
  - (iii) Who heads the school: director (board with consent, čl. 81 st. 3); private school (founding act or statute, čl.
    83 st. 4); acting director (minister, čl. 82, čl. 83 st. 2); dissolved board (minister's commission, čl. 85).
  - (iv) Who decides a move between schools: catchment (Ministry, on request, čl. 42 st. 4–5); move of residence (new
    school must enrol, čl. 42 st. 3); disciplinary (school, Ministry on appeal, čl. 58; C1).
  - (v) Board seats (čl. 84 st. 4): 2 staff, 2 founder-elected, 1 parent (section 4).
- **threshold_grid.** No schedule written. Material:
  - **(a) Progression, the zdk-os-53 shape, not readable by `run.py` as it stands.** Measure: the number of subjects with a
    final 'nedovoljan (1)'. Provisions and the count words:
    - čl. 48 "Učenici koji na kraju školske godine imaju pozitivne ocjene iz svakog nastavnog predmeta prelaze u viši
      razred." (0 → move up);
    - čl. 49 "Učenici završnog razreda koji na kraju školske godine imaju pozitivne ocjene iz svakog nastavnog predmeta
      završili su s uspjehom osnovnu školu." (grade IX, 0 → completes);
    - čl. 50 st. 1 "u viši razred mogu prijeći i učenici od I. do V. razreda. koji na kraju nastavne godine iz najviše
      jednog nastavnog predmeta imaju ocjenu nedovoljan (1)" (I–V, ≤ 1, a permission; čl. 50 st. 3 the teachers' council
      decides);
    - čl. 50 st. 2 "Učenik ne može prijeći dva puta u viši razred ako ima ocjenu nedovoljan (1) iz istog predmeta. Učenik
      prvog razreda ne može ponavljati razred." (a `bool` feature: same subject failed the year before);
    - čl. 50 st. 5 "Učenici od I. do V. razreda s teškoćama u razvoju ne ponavljaju razred, nego prelaze u viši razred"
      (a `bool` feature: difficulties);
    - čl. 51 st. 1 "Učenici predmetne nastave koji na kraju nastavne godine imaju ocjenu nedovoljan (1) iz najviše dva
      nastavna predmeta upućuju se na popravni ispit." (VI–IX, ≤ 2, inclusive);
    - čl. 51 st. 2 "Učenici koji ne pristupe polaganju popravnog ispita ili ne polože popravni ispit ponavljaju razred."
      (exam outcome enum);
    - čl. 51 st. 5 "Učenik završenog razreda koji na kraju nastavne godine ima ocjenu nedovoljan (1) iz jednog predmeta"
      (= 1).
    - Band features: čl. 34 st. 2 "Za učenike od I. do V. razreda nastava se organizira kao razredna, a za učenike od VI. do
      IX. razreda kao predmetna."; čl. 45 st. 1 (descriptive in grade I).
    - Why it is not grid-ready: the count stands before 'nastavnog predmeta' ('iz najviše jednog nastavnog predmeta', 'iz
      najviše dva nastavna predmeta', 'iz jednog predmeta'), not before the unit words 'nedovoljna ocjena' that `run.py`
      counts; 'predmet' is not in `COUNTED_UNITS`. The MH-212 parent recorded the ŽZH equivalent `unsupported` for the same
      reason. A schedule needs a `run.py` extension (a 'predmet' unit with the failing-grade context), or the group stays
      `unsupported`.
    - Expected on a grid: one crossing (čl. 50 st. 2 × st. 5), settled by express words. Holes I–V ≥ 2 and VI–IX ≥ 3, which
      čl. 48 a contrario fills.
  - **(b) Pupil load, eligible as `bound`, nothing expected.** čl. 37 st. 1 "Učenik razredne nastave može biti opterećen s
    najviše četiri sata redovne nastave dnevno, a učenik predmetne nastave s najviše pet sati redovne nastave dnevno."; st.
    4 "Učenik razredne nastave može biti opterećen sa svim oblicima rada najviše 25 sati tjedno, a učenik predmetne nastave
    najviše 30 sati tjedno." Two ceilings on different measures (daily regular teaching, weekly all forms; st. 3 excludes
    electives from 'redovita nastava'). The exception čl. 38 st. 3 ('Iznimno … dulje') needs the Ministry's consent (st. 4).
    Six-day week (čl. 38 st. 2): 6 × 4 = 24 ≤ 25, 6 × 5 = 30 ≤ 30.
  - **(c) Teaching days, nothing expected.** čl. 39 st. 3 "175 nastavnih dana u petodnevnom radnom tjednu, odnosno 210
    nastavnih dana u šesto dnevnom radnom tjednu" with čl. 38 st. 1–2 (five days; six 'ako radi u više od dvije smjene'):
    35 weeks either way.
  - **(d) Transport, km (not a counted unit of `run.py`).** čl. 9 st. 3 "najmanje 4 kilometra" (≥ 4) and čl. 43 "za
    udaljenost veću od 4 kilometra" (> 4): they differ at exactly 4 km, with no conflict (section 4).
  - **(e) Terms of office and interim periods, different offices, no group.** čl. 81 st. 4 "Ravnatelj se imenuje na četiri
    godine"; čl. 82 and čl. 83 st. 2 "na rok koji ne može biti duži od godinu dana"; čl. 85 st. 3 "a najduže tri mjeseca";
    čl. 84 st. 5 "biraju na četiri godine". Beyond the acting director's year no rule appoints another one: a gap lead only,
    since the Zakon o ustanovama the act names (čl. 15 st. 2) is not in corpus.
  - **(f) Employment periods, unsupported.** čl. 68 st. 3 ('90 dana u tijeku godine'), čl. 69 st. 2 ('najdulje godinu dana,
    ali ne kraće od nastavne godine'), st. 3 ('u roku šest mjeseci'), čl. 71 st. 6 ('najranije godinu dana'): mixed
    calendar units and a 'nastavna godina'.
  - **(g) Start age.** čl. 41 st. 1 "s navršenih šest godina života", čl. 5 st. 2 "u pravilu od šest do petnaest godina
    života", against framework čl. 16 st. 2 "do 1. aprila navršava šest godina života". A birth date against cut-offs in
    two acts, one of them delegated (st. 5). The earlier start-age findings were recorded without a schedule. Not proposed
    (section 4).
  - **(h) General success bands, unsupported.** čl. 47 st. 2 ('najmanje 4,50', 'od 3,50 do 4,49', 'od 2,50 do 3,49', '2 do
    2,49'): a computed mean, holes as rounding (as MH-158).
  - **(i) Single thresholds or different addressees.** čl. 27 ('više od tri mjeseca'), čl. 81 st. 1 ('najmanje 5 godina
    radnog iskustva'), čl. 74 st. 1 ('svake tri godine'), čl. 93 ('deset godina'); fines čl. 95 st. 1 (500–2000 KM, as
    printed 'do 500,00 - 2000,00 KM') and st. 2 ('do 500,00 KM').
  - Triage's four groups (čl. 5/age, čl. 27/period, čl. 37/period, čl. 81/period): all `eligible: false`, single provisions.
- **dead_rule.** The conjunctions and cross-references of every article were read. None proposed.
  - Empty only through a wrong reference (mechanical, section 6): čl. 74 st. 5; čl. 56.
  - Live:
    - čl. 12 st. 2 (a list);
    - čl. 50 st. 1 (the grade I limb is empty because grade I is descriptive, but II–V live);
    - čl. 51 st. 5 (live on either reading of 'završenog');
    - čl. 81 st. 1 ('VSS ili VŠS' plus five years, cumulative, satisfiable);
    - čl. 82 (three alternative triggers);
    - čl. 85 st. 2 (its exception, not its rule, is empty);
    - čl. 30 st. 2 ('odgovarajuće se primjenjuje članak 13.').
- **impossible_duty.**
  - Proposed: C4 (weakest).
  - Periods from entry into force: all 2004 text and meetable (section 3). 12/08 holds none, so the BIH-0556/0557 shape is
    absent.
  - Event deadlines read, all meetable:
    - čl. 18 st. 6 (60 days);
    - čl. 23 st. 2–3 (by the start of the school year; by 30 September);
    - čl. 39 st. 5 (30 days before);
    - čl. 44 st. 2 (seven days, section 4);
    - čl. 51 st. 3, 5;
    - čl. 54 st. 1 (three days);
    - čl. 69 st. 3;
    - čl. 81 st. 2 (section 4);
    - čl. 82 (30 days);
    - čl. 98 st. 2 (the schools 'elect' boards whose members the founder appoints, čl. 84 st. 6: dependent on the founder,
      not impossible; spent).
  - Documents: the prijevodnica (čl. 42 st. 7, čl. 44, čl. 95 tač. 6; section 4); the psychophysical assessment before
    enrolment (čl. 41 st. 2–3: commission appointed by the founder every year).
- **definition_defect.** `definitions.py corpus/canton-10/zakon-o-osnovnom-skolstvu`:
  - Output: 2 definitions (D001 'Dijete', čl. 5 ¶4, act scope, 'je'; D002 'redovitom nastavom ne', čl. 37 ¶3, act scope
    inferred, 'smatraju') and 7 aliases (Kanton čl. 1; Okvirni zakon čl. 4; Ministarstvo čl. 7; Osnivač čl. 12; ministar
    čl. 25 ¶5; roditelji čl. 41 ¶4; Zavod za školstvo čl. 94 ¶2). No circles, no same-term pairs, no variants, no
    unresolved references.
  - Answers: D001 is word for word framework čl. 16 st. 6 (another legal order: a control). D002 excludes electives and
    extracurricular work from 'redovita nastava', used once (čl. 37 st. 1): one meaning.
  - Read by hand:
    - čl. 1 st. 3 (scope);
    - čl. 5 st. 1 (nine years, 12/08);
    - čl. 34 st. 2 (class and subject teaching);
    - čl. 36 st. 1 (class, combined class);
    - čl. 37 st. 2 (45-minute lesson);
    - čl. 39 st. 1 (school year);
    - čl. 46 (grades);
    - čl. 47 (general success: C4);
    - čl. 67 st. 1 (professional associates);
    - čl. 78 (organs);
    - čl. 86–88 (professional organs);
    - čl. 92 st. 3, čl. 53 st. 4 (public documents).
  - Notes, none a defect kind:
    - 'Osnivač' is defined as 'Kanton i općina' (čl. 12 st. 1), yet the act also contemplates private founders (čl. 12 st.
      2, čl. 83 st. 4): one definition and wider uses.
    - The alias 'roditelji' is defined only in čl. 41 st. 4, after earlier uses (čl. 26 'roditelji ili skrbnici').
    - 'prijelaznica' (čl. 42 st. 7), 'prijevodnica' (čl. 44) and 'prevodnica' (čl. 92 st. 2, čl. 95 tač. 6) are one
      document.
    - 'Vlada Županije' (čl. 5 st. 6) and 'Vlada Kantona' (čl. 8, 14) are one body.
- **gap.** Express domain, čl. 1 st. 1: "Ovim Zakonom uređuje se djelatnost osnovnog školstva kao dio jedinstvenog sustava
  školstva Kantona 10 (u daljem tekstu: Kanton), a naročito:" (items a–e: founding, organisation and financing; governing
  structures and appointment procedures; status of teachers and staff; status of pupils; other questions); st. 3 adds
  compulsory schooling, other forms and adults. Searched; none claimed:
  - progression cells without 'ponavlja' (outcome by structure, section 4);
  - an acting director beyond a year (subsidiary Zakon o ustanovama not in corpus);
  - grading form in the first half-year of grade II (delegated, čl. 45 st. 5);
  - timing of a director's competition after early dismissal (section 4);
  - appeal deadline for pedagogical measures (no ZUP clause in the act; the FBiH ZUP was not compared);
  - who designates the target school when a transfer is not appealed (the statute, čl. 58 st. 3).
- **temporal_scope.** One version: 12/04 (in force 31 December 2004) with 12/08 (in force 16 December 2008) applied; every
  provision governs together from 16 December 2008. The 7/04 text of the High Representative is not in force and not in
  corpus. Pairs of a 2004 and a 2008 provision read:
  - čl. 84 st. 2 / st. 4–5 (section 4);
  - čl. 44 / čl. 42 st. 7, čl. 95 tač. 6 (section 4);
  - čl. 45 st. 1 / čl. 47 (C4);
  - čl. 34 st. 2, čl. 36, čl. 50 / čl. 47 st. 4 (leftover, section 4);
  - čl. 41 st. 1, 4, 5 / čl. 5 st. 2 (section 4, C3);
  - čl. 58 st. 4–5 / čl. 87 st. 3.
  
  čl. 100 applies the pupil provisions 'od školske 2004/2005. godine', i.e. from 1 September 2004, four months before the
  law's entry into force. On its face that is retroactive, but the same text had been in force provisionally under the High
  Representative's decision of 7/04 (meta.json), so it continues that regime. 7/04 is not in corpus, so no finding can rest
  on it, and nothing in the act still turns on September–December 2004. Not proposed. The framework law is earlier and of
  another legal order, so no posterior applies against it.
- **joint_compliance**, by reading; no Collective module:
  - Board čl. 84 st. 1, 4: 2 + 2 + 1 = 5, consistent. With st. 2 and framework čl. 51 st. 3: met by a 2-1-1-1 split (section
    4).
  - st. 3 and framework čl. 51 st. 4 (national composition): open measures, unsupported.
  - st. 9 (exclusions of the director, assistant director, union leaders): compatible with the seats.
  - Psychophysical commission (čl. 41 st. 2: 'liječnik, psiholog-pedagog i učitelj'): three roles, no count conflict.
  - Remedial exam committee (čl. 51 st. 4), the minister's three-member commission (čl. 85 st. 2): no composition rule.
  - Parents' council (čl. 90 st. 2): an open list.
  - Nothing to report.

## 6. Mechanical, not recorded

- Wrong references (the norms' conditions say which provision is meant):
  - čl. 50 st. 1 'Iznimno od odredbe članka 46.' (čl. 48 is meant; čl. 46 is the grade scale);
  - čl. 56 'akta iz članka 53.i 54.' (čl. 55 seems meant);
  - čl. 74 st. 5 'učitelja iz stavka 3.' (st. 4; st. 3 is the employee whose employment ended);
  - čl. 30 st. 2 'članak 13.' (registration; founding and start are čl. 12–15).
- Printing (meta.json and read):
  - čl. 17 'Broj učenika 1 razrednih odjela';
  - čl. 36 st. 2 'Odluku a tome';
  - čl. 47 st. 2 tač. c 'do 3,49,dovoljan';
  - čl. 95 st. 1 'Novčanom kaznom do 500,00 - 2000,00 KM';
  - čl. 66 st. 1 'Nastavu od 1. do IX. razreda.';
  - čl. 23 st. 2 'do početka školske godine tekuće školske godine' (12/08's replacement);
  - čl. 44 st. 1 opening lower-case 'učenik';
  - čl. 74 st. 6 'Ako učitelj odbije, raspored';
  - čl. 51 st. 5 'Učenik završenog razreda' ('završnog' seems meant);
  - stray full stops listed in meta.json (čl. 26 st. 4 'osnovnog.', čl. 50 st. 1 'razreda.' and others).
- Terms:
  - 'prijelaznica' / 'prijevodnica' / 'prevodnica';
  - 'Vlada Županije' / 'Vlada Kantona';
  - 'roditelji ili skrbnici' / 'roditelji, odnosno staratelji';
  - 'Vijeće roditelja' (čl. 84 st. 5) / 'roditeljsko vijeće' (čl. 90);
  - 'Ministarstvo' / 'resornog ministarstva' (čl. 79 st. 2);
  - 'nastavnika' in a law that otherwise says 'učitelj' (čl. 1 tač. b–c, čl. 25 st. 4, čl. 65, čl. 87 st. 3, čl. 88 st. 3).
- čl. 85 st. 2 'osim prava na davanje prijedloga za imenovanje ili razrješenje ravnatelja' (the board appoints; it does
  not propose).
- čl. 47 st. 4's IV/V split left by 12/08 (section 4).

## 7. Coverage

`python3 scripts/corpus/coverage.py corpus/canton-10/zakon-o-osnovnom-skolstvu`: 411 norms; articles with a norm 100/100;
paragraphs 285: 285 linked / 0 reviewed / 0 unread / 0 ambiguous (100% read); items 32: 32 linked / 0 reviewed / 0 unread /
0 ambiguous (100% read). `triage.py`: fingerprint `489a887f4661fd494bacdc3ed526946eca59b4212c23f46a6dee5f8c082090ec`, 317
units, signals age 2, amount 2, composition 1, count 4, deadline 8, definition 15, exception 3, period 28, sanction 2;
groups 4, eligible 0; leads joint_compliance čl. 84, definition_defect 15; priority 0.

Every entry of the act was read in full: 100 entries, čl. 1–100, none empty. I also read the whole framework law (čl.
1–61) and, of the secondary law, čl. 17, 32, 63, 64, 66, 76, 96, 99, 101, 104 and 106.

Not readable in corpus:

- the High Representative's 7/04 text and the 2004 wording of the provisions 12/08 replaced (only the edit list's first
  words);
- the repealed Zakon o osnovnom školstvu 4/98 (čl. 99);
- the Zakon o ustanovama (čl. 15 st. 2; subsidiary);
- the FBiH Zakon o radu and the Kolektivni ugovor (čl. 20 st. 2, čl. 72);
- the recognition law (čl. 28 st. 2);
- the Zakon o zaštiti pripadnika nacionalnih manjina 12/03 (čl. 25 st. 1);
- the FBiH misdemeanour law (čl. 42 st. 9, čl. 95);
- the cantonal constitution and the FBiH local self-government law (čl. 18 st. 6);
- the Pedagoški standard (čl. 8, 17);
- the Ministry's acts: age limit of enrolment (čl. 41 st. 5), grading (čl. 45 st. 5), early completion (čl. 29 st. 3),
  special programmes (čl. 30), working hours (čl. 33), traineeship and exam (čl. 69 st. 4), teacher rating (čl. 71 st. 3),
  adult education (čl. 75–76), the register (čl. 13 st. 4), forms (čl. 92 st. 2), supervision (čl. 94 st. 4), the parents'
  Naputak (čl. 84 st. 5), the criteria of čl. 55 st. 3;
- schools' statutes and rules (čl. 52 st. 4, čl. 54 st. 3, čl. 58 st. 3, čl. 84 st. 10).

Ambiguous provisions the candidates or drops rest on:

- framework čl. 12 st. 2–3 'pohađanje' / 'izuzet' and whether an appeal decision of the competent ministry is its
  exemption (C1);
- framework čl. 9 st. 2 'samo ako' (C2);
- čl. 41 st. 4 without 'jednu godinu' (C3);
- čl. 47 st. 2 for descriptively graded pupils (C4);
- čl. 41 st. 1 with st. 5 (minimum age or cut-off; start age dropped);
- čl. 84 st. 4 'dva člana bira osnivač' (seats not tied to the founder's ranks; board dropped);
- čl. 44 st. 2 'u roku sedam dana' as a latest date (prijevodnica dropped);
- čl. 50 st. 5 'mogu ponavljati … ako nisu' (a contrario or not).

## Parent session's decisions (MH-230)

Every proposal reread against `show.py article` output for čl. 26, 41, 47, 58, 84 and the framework articles cited.

- **C1 recorded as BIH-0862** (permission_conflict, entity_vs_state, medium), as proposed.
- **C2 recorded as BIH-0863** (permission_conflict, entity_vs_state, low), as proposed (twin of the certified BIH-0555).
- **C3 recorded as BIH-0864** (permission_conflict, entity_vs_state, low), with its weakness in the explanation: the
  collision lies in the literal scope of the permission only, and the Ministry's age-limit act (čl. 41 st. 5) is not in
  corpus.
- **C4 dropped.** The duty (čl. 47 st. 4) and the five values (st. 1–3) exist, but st. 2–3 read with čl. 46 ('Brojčana
  ocjena') speak of numerical grades, and the manner of grading belongs to the Ministry (čl. 45 st. 5), whose act is not in
  corpus. Whether some conduct of the class teacher complies turns on that unread act, so per the honesty rules the
  candidate waits; recorded under impossible_duty as considered and dropped.
- **Progression**: the parent wrote the schedule `k10-os-50` after adding the counted unit 'predmet' (and 'upućuju se' as a
  duty's words) to `scripts/discovery/run.py`: čl. 50 st. 1 × čl. 51 st. 1 by band and count, no overlap
  (`BihLaw/Discovery/K10Os50.lean`). Čl. 34 st. 2 confirms that grade V is class teaching, so the bands are disjoint.
- Board (čl. 84) dropped as the reader proposed; the secondary reader's identical čl. 60 was dropped for the same reason.
