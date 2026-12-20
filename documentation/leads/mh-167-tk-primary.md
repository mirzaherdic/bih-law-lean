# MH-167: Tuzlanski kanton, Zakon o osnovnom odgoju i obrazovanju: reading and leads

Act: `corpus/canton-tuzlanski/zakon-o-osnovnom-odgoju-i-obrazovanju` ("Закон о основном одгоју и образовању", Službene
novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 8/21, 11/21, 22/21, 5/22, 6/22 – presuda Ustavnog suda FBiH U-31/21,
10/22, 11/22, 9/23 – presuda Ustavnog suda FBiH U-25/22, 12/23, 5/25; 166 entries, Serbian Cyrillic with Latin passages
from 5/22 and 5/25). Reader's file for the parent session: nothing here is recorded in `findings/findings.json`.

## 1. Read in full

- **The act, every entry** (čl. 1–156 with 14a, 23a, 31a, 75a, 82a, 102a, 104a, 110a, 114a, 115a): scope and definitions
  (čl. 1, 5, 6), the transitional and final articles (čl. 136–156) first, then the rest in order; with the edit list
  `scripts/corpus/amendments/canton-tuzlanski-zakon-o-osnovnom-odgoju-i-obrazovanju.json` and `meta.json` (which
  provisions 8/21 … 5/25 wrote; their own transitional articles were not applied and are not in corpus).
- **State framework law, every article**: Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini
  (Službeni glasnik BiH 18/03, čl. 1–61), in particular the binding words (čl. 1 st. 16–17, čl. 59 st. 3), catchment
  areas (čl. 12), starting age (čl. 16), religion (čl. 9), parents (čl. 22–28), private schools (čl. 29–32), boards,
  director, councils (čl. 50–55). Certified readings of the same framework articles reread: BIH-0258, BIH-0289,
  BIH-0290, BIH-0298, BIH-0551, BIH-0555, BIH-0259 (rejected_reason: MH-489's reading of 'ravnopravna zastupljenost'),
  BIH-0352; exact-threshold gaps BIH-0449, BIH-0535; penalty-vs-permission BIH-0124.
- **Where the acts meet**: TK Zakon o srednjem obrazovanju i odgoju čl. 101 (hiring and transfers between primary and
  secondary schools), čl. 105 (prison terms), čl. 130 (dormancy of rights); TK Zakon o obrazovanju odraslih čl. 1–3, 7,
  10, 15, 27, 28, 30, 32, 55, 61, 62 (adult primary schooling). FBiH Zakon o radu (Službene novine Federacije BiH 26/16 …
  39/24) čl. 1, 22, 23, 94, 96, 97 as the general labour act the primary law cites (čl. 75a st. 3, 82 st. 13, 82a st. 2,
  113 tač. ј).

## 2. Proposed candidates

### C1. School-starting age: six by 1 September (TK) vs six by 1 April (framework)

Title: *School-starting age: compulsory education begins in the calendar year in which the child turns six by 1 April,
one year earlier only on the parents' initiative or with their consent (Okvirni zakon o osnovnom i srednjem obrazovanju
čl. 16 st. 2, 4) vs Tuzlanski kanton starts compulsory education in the calendar year in which the child turns six by
1 September, and fines a parent who does not enrol it (Zakon o osnovnom odgoju i obrazovanju čl. 6 st. 2, čl. 27 st. 1,
čl. 135)*. Kind `duty_conflict`, scope `entity_vs_state`, severity **high** (every child born 2 April – 1 September,
each year). Same shape as BIH-0551 (ZP), BIH-0289 (RS), BIH-0258 (USK), all certified.

Norms (all quotes checked against `show.py article`):
1. Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini, Službeni glasnik BiH 18/03, čl. 16 st. 2:
   "Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava šest godina života"
2. same, čl. 16 st. 4: "Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja i uz konsultacije s
   drugim stručnim i nadležnim institucijama, mogu dozvoliti jednu godinu ranijeg ili odgođenog početka obaveznog
   obrazovanja, ukoliko je to u najboljem interesu djeteta."
3. Закон о основном одгоју и образовању (gazette above), čl. 6 st. 2: "Обавезно образовање почиње у календарској години
   у којој дијете до 1. септембра навршава шест година живота"
4. same, čl. 5 st. 1: "Школски обвезник је дијете које у календарској години до 1. септембра наврши шест година живота"
5. same, čl. 27 st. 1: "Родитељи су обавезни уписати своје дијете у школу и обезбиједити да дијете редовно похађа школу
   током периода трајања обавезног образовања."
6. same, čl. 135 (unnumbered first paragraph; `čl. 135 st. 1` does not resolve): "Новчаном казном од 200 до 1.000 КМ
   казниће се за прекршај родитељ ако не упише дијете у школу"
7. same, čl. 6 st. 3 (the exception): "Министарство може на захтјев родитеља, старатеља или усвојиоца (у даљем тексту:
   родитељи) дозволити ранији почетак обавезног образовања за дијете које до 31. децембра навршава шест година живота,
   односно једну годину одгођеног почетка обавезног образовања, уколико је то у најбољем интересу дјетета."
8. same, čl. 49 st. 3: "Упис у редовну школу врши се током мјесеца марта"; čl. 37 st. 1: "Школска година траје од 1.
   септембра текуће до 31. августа наредне године."
9. Okvirni zakon čl. 1 st. 16: "nadležne obrazovne vlasti) … obavezni su primjenjivati i poštivati principe i norme
   utvrđene ovim zakonom"; čl. 59 st. 3: "Svi zakoni u entitetima, kantonima i Brčko Distriktu BiH, kao i drugi
   odgovarajući propisi iz oblasti obrazovanja uskladit će se s odredbama ovog zakona".

Reasoning. Addressees: parents (duty to enrol, fine), the school (enrolment in March from the municipal list of
'школски обвезници', čl. 49 st. 1–3), the Ministry (deferral). The TK text copies the framework sentence word for word
and changes only the date (1. aprila → 1. септембра), so the cut-off reading certified in BIH-0289/0551 applies even more
plainly: compulsory education begins in the first calendar year by whose 1 September (TK) / 1 April (framework) the child
is six. Witness: a child born 15 May 2020 in Tuzla, no deferral requested or allowed. It is six on 15 May 2026, before
1 September 2026: under TK it is a 'школски обвезник' of 2026, its compulsory education begins in 2026 (school year
2026/27), the parents must enrol it in March 2026 (čl. 27 st. 1, fine čl. 135). Under the framework it is not six by
1 April 2026, so its compulsory education begins in 2027; a start in 2026 is 'jednu godinu ranijeg … početka', lawful only
on the parents' initiative or with their consent (st. 4). No conduct honours both: enrolling in 2026 without the parents'
initiative/consent breaks the framework; not enrolling breaks TK čl. 27 st. 1. The TK exception (čl. 6 st. 3) only
removes children whose parents ask for a deferral and get it (the Ministry 'може'); a refused request makes the witness
stronger (parents who object, compelled anyway). Controls: born in February (six by 1 April) or in October (not six by
1 September): no collision. Priority: different legal orders, no specialis/posterior between them, no clause of either
act defers to the other. Binding force: as BIH-0551, the framework binds cantons by its own words (čl. 1 st. 16, čl. 59
st. 3); education is not a state competence (Constitution BiH čl. III st. 1, 3 a), and MH-149 left precedence open: if the
framework does not bind, no finding. The TK act does not cite the Okvirni zakon by name (its only 'оквирн' is the
Framework Convention, čl. 8 st. 8), but copies framework čl. 2–4, 9, 16 st. 6, 23–28, 34–37, 40–41 nearly verbatim (TK čl. 2–4, 11, 6 st. 1, 26–32) and binds
public schools to the common core (čl. 33 st. 3). Doubts: (1) the cut-off reading (certified twice); (2) 'до 1.
септембра' inclusive or not changes only the edge day; (3) the Ministry's enrolment bylaw is not in corpus and cannot
change the law's words.

### C2. Leaving the catchment-area school on best interest alone (5/25) vs framework čl. 12 st. 2–3

Title: *Enrolment outside the catchment area: only by the competent ministry, in exceptional cases, where needed to
protect the child's rights and in its best interest (Okvirni zakon čl. 12 st. 2–3) vs Tuzlanski kanton lets the
Ministry consent where it finds the enrolment in the child's best interest, which includes the distance to the parents'
workplace, without any right of the child to protect (Zakon o osnovnom odgoju i obrazovanju čl. 21 st. 4–6, as replaced
and inserted by 5/25)*. Kind `permission_conflict`, scope `entity_vs_state`, severity **medium**. Narrower sibling of
BIH-0298 (certified, RS): here the competent ministry acts, so the collision rests on the framework's conjunction 'i'.

Norms:
1. Okvirni zakon čl. 12 st. 1: "Sve javne osnovne škole imaju upisno područje. Svi učenici u dobi obaveznog pohađanja
   nastave upisuju se u školu u upisnom području u kojem su nastanjeni."
2. čl. 12 st. 2: "Pohađanje određene škole je obavezno, osim ako učenik ne pohađa privatnu školu ili je izuzet od
   pohađanja škole kao što je to predviđeno ovim zakonom."
3. čl. 12 st. 3: "Na zahtjev roditelja djeteta, nadležno ministarstvo može, u iznimnim slučajevima, dijete izuzeti od
   obaveze pohađanja određene škole iz ovog člana, ako je to potrebno da bi se zaštitila prava djeteta i ako se nađe da
   je to najbolje u interesu djeteta."
4. Закон о основном одгоју и образовању čl. 21 st. 4: "Iznimno, s ciljem osiguranja najboljeg interesa djeteta,
   Ministarstvo može, na zahtjev roditelja, dati suglasnost za upis djeteta u školu izvan školskog područja kojem dijete
   kao školski obveznik pripada"
5. čl. 21 st. 5: "Suglasnost iz stavka (4) ovog članka Ministarstvo može dati radi zaštite prava djeteta ili ako nađe da
   je to u najboljem interesu djeteta"
6. čl. 21 st. 6: "Pod najboljim interesom djeteta, u smislu stavka (5) ovog članka, podrazumijeva se boravak djeteta u
   produljenom boravku u okviru predškolske ustanove, udaljenost mjesta uposlenja roditelja"
7. Context: čl. 21 st. 3 "Сви ученици у доби обавезног похађања наставе уписују се у школу на школском подручју на којем
   имају мјесто пребивалишта/боравишта"; čl. 133 st. 1 "Novčanom kaznom od 2.000 do 5.000 KM kaznit će se za prekršaj
   škola: … ako postupi suprotno odredbi članka 21. stavak (4) i upiše učenika s drugog školskog područja bez suglasnosti
   Ministarstva"; binding words as C1 norm 9.

Reasoning. Framework: attending the catchment-area school is compulsory; the only exemption (st. 2 'kao što je to
predviđeno ovim zakonom') is st. 3, whose two conditions are joined ('potrebno da bi se zaštitila prava djeteta **i**
… najbolje u interesu djeteta'). TK st. 5 joins them with 'ili', and st. 6 fills 'best interest' with ordinary family
reasons (extended stay in a preschool, distance to the parents' workplace, extracurricular activities). Witness: a
seven-year-old in Tuzla whose parents both work next to a school of another area; they ask the Ministry; it finds the
enrolment in the child's best interest because of the workplace distance (st. 6); no right of the child is at risk; both
schools in the canton, capacity free. TK: the Ministry may consent and the school may enrol (no fine, čl. 133 st. 1
tač. e). Framework: the child must attend its catchment school; the exemption needs a right of the child to protect.
Priority as C1 (different orders, no deferring clause). Doubts: (1) 'potrebno da bi se zaštitila prava djeteta' is an
open term decided by the ministry; the witness needs it not met. The 5/25 legislature deliberately wrote 'ili' and listed
family-convenience reasons, which supports the reading that st. 5 reaches cases with no right at stake, but a ministry
could characterise every such case as protecting a right (open_terms). (2) The State-competence doubt of C1. (3) 'Iznimno'
(st. 4) matches the framework's 'u iznimnim slučajevima'; no difference there. 5/25's dates are not in corpus (its
entry-into-force article was not applied); read them from the issue if the candidate is dated.

### C3. Prison term of exactly three months: neither dismissal (čl. 87 st. 2) nor suspension (čl. 87 st. 3)

Title: *School employee unfit for work with children and finally sentenced to exactly three months' imprisonment: the
contract is terminated for a term 'дужем од три мјесеца' (Zakon o osnovnom odgoju i obrazovanju čl. 87 st. 2) and the
employee suspended for a term 'краћем од три мјесеца' (st. 3); for exactly three months the act gives no outcome*.
Kind `gap` (candidate only), scope `intra_act`, severity **medium** (three months is a common sentence). Shape of
BIH-0535 / BIH-0449 (strict 'дужем од' / 'краћем од' on the same number).

What each paragraph orders, exactly:
- st. 1 declares 'неподобан за рад са дјецом' an employee finally sentenced to imprisonment for an offence of the listed
  groups, unless rehabilitated. It is a status; it orders nothing by itself.
- st. 2: to that person (st. 1), sentenced to serve imprisonment 'дужем од три мјесеца', the contract 'отказаће се' on
  the day the judgment becomes final, without notice period (a duty of the school/director).
- st. 3: if an employee ('запосленик школе', not limited to st. 1 offences) is sentenced to serve 'краћем од три
  мјесеца', the director 'донијеће одлуку о суспензији' for the term served plus at most 15 days; the employee must
  report back within 15 days after serving, otherwise immediate dismissal without notice.
- st. 4: dismissal where unfitness is found later and the person concealed the information at hiring; st. 5: the same
  applies to the director (premature dismissal by the board).
- Exactly three months: neither st. 2 nor st. 3. The suspension grounds of čl. 88 (indictment st. 1, investigation
  st. 2, detention 'притвор' st. 4, disciplinary proceedings st. 5) do not include serving a sentence. The general act
  does not fill it: FBiH Zakon o radu čl. 94 tač. h ends the contract only 'ako radnik bude osuđen na izdržavanje kazne
  zatvora u trajanju dužem od tri mjeseca - danom stupanja na izdržavanje kazne', the same strict bound. So the employee
  is neither dismissed nor suspended, is absent three months without a suspension decision, and comes back to work with
  children though st. 1 calls him unfit.

Norms:
1. Закон о основном одгоју и образовању čl. 87 st. 1: "За рад са дјецом неподобан је запосленик школе који је
   правоснажном пресудом осуђен на казну затвора"
2. čl. 87 st. 2: "Лицу из става (1) овог члана, које је правоснажном пресудом осуђено на издржавање казне затвора у
   трајању дужем од три мјесеца даном правоснажности пресуде, отказаће се уговор о раду без обавезе поштовања прописаног
   или уговореног отказног рока."
3. čl. 87 st. 3: "Ако је запосленик школе правоснажном пресудом осуђен на издржавање казне затвора у трајању краћем од
   три мјесеца, у том случају, за период издржавања казне затвора и период од најдуже 15 дана након издржане казне
   затвора, у складу са чланом 88. овог закона, директор школе донијеће одлуку о суспензији запосленика са послова и
   радних задатака."
4. Domain: čl. 1 st. 1 "статус наставника и других запосленика школе" (the act governs the status of school employees);
   the article itself settles each sentenced unfit employee by the length of the term.
5. Zakon o radu, Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24, čl. 94
   tač. h: "ako radnik bude osuđen na izdržavanje kazne zatvora u trajanju dužem od tri mjeseca - danom stupanja na
   izdržavanje kazne"; čl. 1: "ako drugim zakonom ili međunarodnim ugovorom nije drugačije određeno".

Situation: a class teacher of a TK primary school is finally sentenced to three months' imprisonment for an offence
against life and limb (st. 1 group), not rehabilitated. Searched: čl. 75a, 81, 85–88, 100, 107, 113 of the act; Zakon o
radu čl. 94, 96, 97; the secondary law čl. 105–106 (the same hole, see section 3). Doubts the parent must weigh: (1)
**Discretion in the general act**: Zakon o radu čl. 96 st. 1 tač. b ("Poslodavac može otkazati radniku ugovor o radu,
uz propisani otkazni rok, ako: … radnik nije u mogućnosti da izvršava svoje obaveze iz radnog odnosa.") may give the
employer a power to dismiss with notice during the three months' absence or for the legal unfitness of st. 1; a power to
decide is an outcome (defects.md), and if this applies there is no gap. It is usually read of lasting incapacity, and
st. 2 shows the act treats a term of more than three months as the case for dismissal, so it is unclear. (2) The units:
sentences are pronounced in months or days; 'exactly three months' is a single value, but a common one. (3) Gap has no
proof predicate; candidate only. This is the brief's threshold-grid candidate: st. 2 and st. 3 sort the same persons by
the same measure (the term), strictly above and strictly below one number.

### C4. Fine for not extending teaching (čl. 134 st. 1 item б) vs the 90 % permission of čl. 40 st. 2 (5/25)

Title: *School that ends the teaching year without the full annual fund of lessons but with at least 90 % of the contents:
allowed to end the year (Zakon o osnovnom odgoju i obrazovanju čl. 40 st. 2, as replaced by 5/25) vs fined 1.000–3.000 KM
for not extending teaching 'када није реализован годишњи фонд наставних часова и реализовани програмски садржаји'
(čl. 134 st. 1 item б, left unchanged by 5/25)*. Kind `permission_conflict`, scope `amendment`, severity **low**. Shape of
BIH-0124 (certified: the offence's own words wider than the rule it cites).

Norms:
1. Закон о основном одгоју и образовању čl. 40 st. 2: "nije ostvarila godišnji fond nastavnih časova, može završiti
   nastavnu godinu ukoliko je u okviru ostvarenog fonda nastavnih časova realizirala najmanje 90% nastavnih sadržaja svih
   nastavnih predmeta, u suprotnom obvezna je produljiti nastavu dok ne realizira najmanje 90% nastavnih sadržaja svih
   nastavnih predmeta."
2. čl. 134 st. 1 (Cyrillic item б has no `tač.` form): "Новчаном казном od 1.000 do 3.000 KM казниће се за прекршај
   школа: … ако не продужи наставу када није реализован годишњи фонд наставних часова и реализовани програмски садржаји
   (члан 40. став (2))"
3. Context: čl. 40 st. 1 "Школа је дужна да у току школске године оствари наставни план и програм, односно годишњи фонд
   наставних часова."

Reasoning. Witness: in June a TK primary school, after a flood closed it for two weeks, has realised 92 % of the contents
of every subject and not the annual fund of lessons; it ends the teaching year. čl. 40 st. 2 (5/25) allows it ('може
završiti'); item б fines a school that does not extend teaching when the fund of lessons and the contents were not
realised. The amendment: 5/25 čl. 8 replaced čl. 40 st. 2 (the base text began 'Ако се утврди …' and required an
extension; its full words are not in the edit list) and 5/25 čl. 28 changed čl. 134's amounts and items g)–k) but kept
item б's description. Same act; neither is the more special for this witness (the permission is the narrower rule on the
90 % schools, the fine names no threshold), and 5/25 is the posterior for both (it set item б's amount), so posterior does
not settle it. Doubt: a court may read the offence through the provision it cites ('(члан 40. став (2))'), fining only a
breach of the duty below 90 %; that reading corrects the offence's text (as noted in BIH-0124). čl. 40 st. 3 (a minister's
decision to end the year with fewer lessons or contents) gives a second witness. Dates of 5/25 not in corpus.

### C5 (weaker companion of C4). Fine for weekly overload (čl. 134 st. 1 item а) vs čl. 39 st. 5

Title: *School that, on the Ministry's special decision, loads pupils with more lessons than the plan foresees to make up
lost lessons (Zakon o osnovnom odgoju i obrazovanju čl. 39 st. 5) vs fined 1.000–3.000 KM 'ако ученици имају више од
наставним планом и програмом предвиђених наставних часова у току једне радне седмице' (čl. 134 st. 1 item а)*. Kind
`permission_conflict`, scope `intra_act`, severity **low**. Propose only if C4 is recorded: same reading, no amendment.

Norms: čl. 39 st. 5 "Изузетно, школа може оптеретити ученике наставом и осталим видовима непосредног одгојно-образовног
рада и већим бројем часова од броја утврђеног у ставу (3) овог члана, у случају надокнаде часова интензивном наставом, а
на основу посебне одлуке Министарства."; čl. 39 st. 3 "Школа број наставних часова у току радне седмице утврђује у
склопу заједничких језгри наставних планова и програма"; čl. 134 st. 1 "Новчаном казном od 1.000 do 3.000 KM казниће се за
прекршај школа: … ако ученици имају више од наставним планом и програмом предвиђених наставних часова у току једне радне
седмице (члан 39.)". Also čl. 46 st. 2 (an experimental school may be allowed to depart from the 'дневног и седмичног
оптерећења ученика часовима').

Witness: after an interruption, the Ministry decides intensive make-up teaching; grade VII pupils get 33 lessons in a
week, the plan foresees 30. Allowed by st. 5, fined by item а as worded. Doubt: item а cites the whole of čl. 39,
st. 5 included, which makes the 'read through the citation' answer stronger than in C4; make-up lessons are lessons of the
plan delivered later, which a reader may say are 'предвиђени' by the plan.

## 3. Earlier leads (`mh-166-tk-education.md`, "Zakon o osnovnom odgoju i obrazovanju"), each dispositioned

| Lead | Disposition | Reason |
|---|---|---|
| čl. 82a st. 1: 5/25's 'izuzev ukoliko posljednji ugovor … nije ugovor predviđen stavkom (3)' inverts the exception | dropped (flagged) | Read literally, st. 1 converts a chain of fixed-term contracts over three years only where the last contract **is** a st. 3 contract (the inserted 'izuzev ukoliko … nije') and never a st. 3 contract (its own closing 'изузев уговора … из става (3)', and st. 3 itself): no chain converts. Both limits are introduced by 'izuzev', i.e. exceptions, and a rule that exceptions empty is not a dead_rule (defects.md, `deadRule_exceptions`); read as conditions they would contradict each other (then a dead_rule on its own conditions: the parent may weigh this). No express purpose article (no inverted_rule). No norm of the act grants conversion against it; Zakon o radu čl. 22 st. 4 (conversion after three years) yields by its čl. 1 ('ako drugim zakonom … nije drugačije određeno'). The legislature evidently meant 'unless the last contract is a st. 3 contract' (st. 3 as 5/25 rewrote it). Recorded nowhere; a drafting slip with real effect, outside the five kinds. |
| čl. 82 st. 9 'kandidat sukladno stavku (3)'; čl. 141 st. 8 → čl. 82 st. (9); čl. 138 st. 2 → čl. 82 st. (11) | mechanical (st. 9 not an error) | st. 9 reads sensibly ('after the competition, no one can be hired, also not under the without-competition cases of st. 3'; the secondary law čl. 101 st. 10 says the same with its st. 4). čl. 141 st. 8 (Programme now st. 10) and čl. 138 st. 2 (minister's regulation now st. 12; st. 7 the instruction) are references left by 5/25's renumbering; čl. 138, 141 st. 8 are spent transitional rules. |
| Three bodies adopt the regulation of čl. 104 st. 16 (minister čl. 138 st. 2, Ministry čl. 147 st. 1, Government čl. 152 st. 1); čl. 138 st. 1 → čl. 105 st. (4) | dropped (temporal) / mechanical | Each is a transitional duty counted from its own law (9/15, 14/18, 14/19), written when čl. 104 st. 16 named that body; all periods ended (2016, 2019, 2019/20), and only čl. 104 st. 16 (Government) governs now. Spent duties do not collide on any day both govern in a way a defect kind captures. čl. 138 st. 1 citing čl. 105 st. 4 (no regulation) and čl. 83 st. 1 (the minister, not the Ministry): mechanical, spent. |
| čl. 114 st. 3 'uslove za razrješenje iz stava (1)' | mechanical | Grounds are in čl. 113; st. 1 lists proposers. Meaning plain. |
| čl. 134 item б vs čl. 40 st. 2 (90 %) | **candidate C4** | See above; item а vs čl. 39 st. 5 added as C5. |
| čl. 100 st. 2 vs čl. 105 st. 1 item д (board decides, and decides 'у другом степену') | dropped | No conduct is barred by either: the board decides once. Who is the first instance (the Pedagoški zavod's finding, čl. 100 st. 1, or the director, čl. 81 st. 1) is a procedural oddity, not a collision. |
| čl. 87 st. 2–3 (exactly three months) | **candidate C3** | See above. Same hole in the secondary law čl. 105 st. 2–3 ('дужем од' / 'краћем од три мјесеца') and the preschool law čl. 57a st. 2–3: for the readers of those acts. |
| čl. 90 st. 3 vs čl. 89 st. 2 (six lessons above the norm vs cap of 25) | dropped | The cap is 'у оквиру 40-часовне радне седмице'; the extra lessons are 'прековремени рад' (čl. 90 st. 4), i.e. outside the 40-hour week, and čl. 90 st. 3 is an express 'Изузетно' for a narrow case (competition failed, no instructor). Whether norm + 6 exceeds 25 depends on the teaching norm of the Pedagoški standardi (čl. 90 st. 1), not in corpus. |
| čl. 104 st. 5: a three-member board reflecting the national structure | dropped | Open measure (census structure of pupils, parents, staff and community), joint compliance unsupported. TK says 'по важећем попису', framework čl. 51 st. 4 'u principu prema popisu … 1991' with 'u datom trenutku': no determinate seat count collides. Composition 1 founder/local community + 1 staff + 1 parent meets framework čl. 51 st. 3 on MH-489's reading (every group represented, none more than one ahead). |
| čl. 58 st. 1 vs st. 4 (passing grades of numerical subjects vs all subjects) | dropped | A pupil with a failing grade has 'недовољан' (st. 3) whatever the mean; for the others the passing numerical grades are all numerical grades; descriptive grades cannot enter a mean, and facultative grades are excluded (čl. 57 st. 6). st. 4 states the method on st. 1's set. |
| čl. 55 'посебних програма из члана 51'; čl. 39 st. 5 'утврђеног у ставу (3)' | mechanical / not an error | čl. 55 points near the special programmes (čl. 51 st. 5, čl. 53 st. 5). čl. 39 st. 3 does fix the weekly number ('у склопу заједничких језгри') as well as the daily caps, so st. 5's reference fits. |
| čl. 21 (5/25): st. 1 areas only for Assembly schools, st. 3 binds all pupils | dropped | st. 3's 'односно школу која је најближа' covers pupils of schools with no area; st. 4 and čl. 133 st. 1 tač. e make a school outside the area need the Ministry's consent. Against framework čl. 12 st. 1 ('Sve javne osnovne škole imaju upisno područje'): the TK law is silent on areas of city/municipal public schools, it does not forbid them; silence is no collision. The real divergence in čl. 21 is st. 5's 'ili': **candidate C2**. |
| čl. 5 st. 1 (six by 1 September) vs čl. 6 st. 3 (earlier start for six by 31 December) | dropped | st. 3 is the express exception for an earlier start on the parents' request; no collision. Against the framework: **candidate C1**. |
| čl. 153: 6/20 applied from the school year 2019/2020, begun before 6/20 | dropped (temporal) | A retroactive date of application is not one of the kinds; the provisions 6/20 added are not marked in the consolidated base (probably the matura powers of čl. 57 st. 11–12), and a power exercised after publication governs no earlier conduct. |
| Printing slips ('Владе Канона' čl. 95 st. 2, 'Одуку/одуку' čl. 67 st. 5, 86 st. 1, item х of čl. 105 st. 1 ending in a full stop) | mechanical | Also 'Одука' čl. 108 st. 13, 'одуке' čl. 122 st. 3 tač. а, 'интерено' čl. 111 st. 1 tač. ф, item у of čl. 122 st. 3 and item h of čl. 134 st. 1 ending in a full stop. |
| 5/25 čl. 18, 24 delete čl. 104a, 114a already annulled by U-25/22 | mechanical | Nothing left to delete; meta.json records it. |

## 4. Considered and dropped

- **Foreign children staying up to three months** (čl. 10 st. 2 'боравити дуже од три мјесеца' vs framework čl. 4 st. 1,
  čl. 16 st. 1, 5, and the act's own čl. 4 st. 1, čl. 6 st. 1 'свој дјеци'): čl. 10 st. 2 confers a right; reading it as
  denying education to others needs an a contrario that the act's own čl. 4 st. 1 and čl. 6 st. 1 contradict, and no
  provision lets a school refuse a child. Unlike BIH-0352 (Brčko charges fees), nothing is charged or refused. Not proposed.
- **Duration 'до навршене петнаесте године'** (čl. 5 st. 1, čl. 6 st. 2) vs framework čl. 16 st. 2 ('ne može biti kraći od
  osam godina'): a deferred child born in January ends compulsory schooling after 7 years 4 months, and čl. 61 st. 8 lets
  the teachers' council remove regular status at 15. Dropped on the programme reading of the framework (the compulsory
  programme lasts at least eight years; TK's has nine grades, čl. 72 st. 2, 140); the per-child reading is possible but
  not taken.
- **Religious education**: čl. 11 st. 2, 4 track framework čl. 9 st. 2, 4. čl. 34 st. 2 (an elective or facultative
  subject becomes compulsory once chosen) does not name vjeronauka as elective; unlike BIH-0555 (ZP čl. 24 st. 2), no TK
  provision binds a pupil to religious classes. Not proposed.
- **Parents' council elects the parents' board member** (framework čl. 53 st. 3 tač. f) vs TK (council 'утврђује
  приједлог', čl. 118 st. 3; Government appoints after a competition, čl. 104 st. 3, 7): framework čl. 51 st. 3 leaves the
  procedure to law; appointment on the council's proposal is a procedure (as MH-146 dropped the RS version).
- **Church-founded public school** (čl. 12 st. 3: the founder regulates curriculum, textbooks, hiring, choice of director
  and board by its acts) vs čl. 33 st. 3 (express 'ако овим законом није другачије одређено'), čl. 48 st. 1, 82, 104, 108
  (specialis, 'Изузетно'); vs framework čl. 31 st. 2 / 42 (common core) and čl. 52 st. 1 (board appoints the director):
  regulating the curriculum and 'избор директора' does not by its words allow dropping the common core or taking the
  appointment from the board. Not proposed (the secondary law čl. 13 st. 5 is another reader's).
- **School-starting age, deferral side**: TK's deferral and earlier start need the parents' request (čl. 6 st. 3), which is
  narrower than framework čl. 16 st. 4 ('na inicijativu ili uz saglasnost'); no BIH-0290/0552 analogue. čl. 51 st. 7
  (special school first grade up to nine) permits a late enrolment; it does not move the start of compulsory schooling.
- **Social-care children** (čl. 68 st. 2: the school nearest the institution) vs framework čl. 12 st. 1: the institution is
  where the child lives; the act itself treats the nearest school as the area school's alternative (čl. 21 st. 3). Too
  thin to propose.
- **Grade progression** (čl. 61 st. 2–6): finite cases by grade × failing grades; the only case with no outcome is a pupil
  of grade IV–V with one failing grade whose class council or parents refuse the consent of st. 3. Progression is
  delegated to the minister's regulation (čl. 56 st. 7), not in corpus, so no gap can be claimed (as MH-158 for the ZP
  director's term).
- **Adult primary schooling**: TK Zakon o obrazovanju odraslih čl. 61 (in force the eighth day after 18 August 2015,
  čl. 62) makes the provisions of the 'Закон о основном одгоју и образовању' on adult education cease to apply; both laws
  are in 9/15, and which primary law (6/04 or 9/15) and day it means is not settled in corpus. Either way no collision:
  primary čl. 49 st. 3 (enrol adult learners no later than ten days before adult teaching) and adult čl. 28 st. 2 (a
  competition at least a month before the school year) can both be met; čl. 5 st. 7 ('лице старије од 15 година') and
  adult čl. 27 st. 2 agree; čl. 72 st. 2 / adult čl. 30 st. 3 concern different persons.
- **Secondary law where it meets**: čl. 82 st. 3 tač. а, б, е, г, st. 14 vs secondary čl. 101 st. 4 tač. а, д, е, г, st. 14:
  each law governs hiring by its own schools; the differences (primary б without the schools' agreement, secondary д with
  it; primary а through the redeployment Commission) never govern one hiring. čl. 109 vs secondary čl. 130: the same rule.
- **Fines overlapping** (čl. 133 vs 134): no conduct is named by two items with different ranges (unlike the secondary
  law's čl. 164 aa / 165 f); čl. 133 st. 1 tač. b ('не ради сукладно Pedagoškim standardima', 2.000–5.000) would overlap
  čl. 134 items only if every duty that mentions the Standards (čl. 82 st. 11, čl. 89 st. 1) were read into čl. 14 st. 1.
- **Board and director vs framework**: board appoints the director with the founder's or Ministry's consent (čl. 105 st. 1
  tač. х, čl. 108 st. 8–10) as framework čl. 52 st. 1 requires; the secretary or a Ministry-authorised person carrying on
  'неопходни' tasks without a director (čl. 110a st. 2–3) is not an appointment (contrast BIH-0553). Unpaid voluntary
  board office (čl. 104 st. 10) matches framework čl. 51 st. 5.
- **Labour-law pairs**: čl. 87 st. 2 (dismissal on finality) vs Zakon o radu čl. 94 tač. h (end of contract on starting to
  serve): settled by the labour law's čl. 1 deferral to special laws. čl. 91 (leave up to 35 days, carry-over to 30 June)
  not compared further (collective agreement not in corpus).

## 5. Techniques

- **semantic**: every article read against the others and against the framework law; pairs above. Proposed C1, C2, C4,
  C5; C3 under gap.
- **finite_case**: čl. 61 st. 2–6 (grade × number of failing grades) enumerated by hand: no overlap; one hole (IV–V, one
  failing grade, consent refused), dropped (bylaw not in corpus). čl. 58 st. 2–3 (general success) see threshold_grid.
- **threshold_grid**: provisions with amounts, counts, periods, percentages: čl. 9 st. 7 (minority share 'најмање једну
  трећину' / 'једну петину'), čl. 10 st. 2 (stay > 3 months), čl. 14 st. 5 (> 2 km), čl. 15 st. 1 (9/9/6 classes), čl. 33
  st. 6 (≤ 30 %), čl. 37 st. 2–3 (185/175, 170/160 days), čl. 39 st. 3–4 (4/5/6 a day, 20/25/30 a week by grades I–III,
  IV–VI, VII–IX), čl. 40 st. 2 (90 %), čl. 51 st. 7 (nine years), čl. 58 st. 2 (averages), čl. 60 st. 2 (more than half the
  lessons), čl. 61 (grades, failing grades, ages 15/18), čl. 75a st. 1 tač. b (18–65), čl. 87 st. 2–3 (prison term), čl. 90
  st. 3 (six lessons), čl. 104 st. 1, 14 (three members, 90 days), čl. 106 st. 2 (five years), čl. 110 st. 3 (six months),
  čl. 110a st. 4 (60 + 60 days), čl. 116 st. 1 (> 25 classes), čl. 133–135 (fine ranges). **Grid-eligible groups** (two or
  more provisions sorting the same cases by the same measure):
  (a) **čl. 87 st. 2 'у трајању дужем од три мјесеца' / st. 3 'у трајању краћем од три мјесеца'** (prison term of a
  sentenced employee): hole at exactly three months → **C3**. The same group in the secondary law čl. 105 st. 2–3.
  (b) **čl. 58 st. 2 tač. а–д 'најмање 4,50' / 'најмање 3,50' / 'најмање 2,50' / 'најмање 2,00 а нема недовољних'** (the
  mean of a pupil without failing grades): the bands have lower bounds only, so every mean of 2,50 or more falls in two to
  four bands (4,60: одличан and врло добар …). Dropped: the overlap covers almost every pupil, which shows the list is
  ordered (the highest band reached), a reading no school or court would doubt; no two outcomes are ever asked of anyone.
  The parent may put it on a grid if it wants the literal reading recorded.
  (c) čl. 9 st. 7 (≥ 1/3 → teaching in the minority language; 'ако чине једну петину' → additional teaching): read as
  written the second limb names one value, read as 'at least' the bands overlap with compatible outcomes; shares in
  between are still covered by st. 1 (mother-tongue teaching for every minority pupil). No gap, no clash.
  (d) čl. 39 st. 3–4: the grade bands partition I–IX, and 5 × daily cap = weekly cap; nothing to find.
  The triage group **čl. 134/amount** (st. 1 school 1.000–3.000 KM, st. 2 responsible person 500–1.500 KM, st. 3 board
  members 500–1.500 KM) is **not** grid-eligible in substance: the amounts are fine ranges for different addressees, not
  thresholds on a measure of the situation; no two provisions sort the same cases by an amount. The triage group čl. 40/
  percent (one provision) has nothing to compare; its permission is the subject of C4.
- **dead_rule**: conjunctions read in čl. 6 st. 3, 15 st. 1, 21 st. 5, 61 st. 3–6, 82 st. 3–9, 82a, 87, 88 st. 1, 106
  st. 2, 107, 141 st. 1–7: each can hold. čl. 82a st. 1 is emptied by its two exceptions (not a dead_rule, section 3).
  čl. 150 applies čl. 14 st. 4 tač. б, which no longer exists since 8/21 (spent, LINT already).
- **impossible_duty**: no period 'од дана ступања на снагу овог закона' exists in the act: every transitional period names
  its law (9/15 in čl. 136–138, 141–143; 6/16 in čl. 145; 14/18 in čl. 147–149; 14/19 in čl. 151–152), and the amending laws
  8/21–5/25 inserted no period counted from 'this law' (searched 'снагу овог', 'snagu ovog', 'у року', 'u roku'). Their own
  transitional articles (8/21 čl. 19–21, 10/22 čl. 14–17, 11/22 čl. 2–3, 12/23 čl. 4–5, 5/25 čl. 29–31) were not applied and
  are not in corpus: they count from the amending law itself and are no BIH-0556 pattern, but unread. Event deadlines read
  (čl. 25 st. 5–6, 27 st. 3, 42 st. 3–5, 48 st. 3, 49 st. 2–4, 63, 85 st. 1, 87 st. 3, 88, 108 st. 1, 110a st. 4): all meetable.
- **definition_defect**: definitions.txt lists nine definitions of this act, no circle, and pairs only with other acts
  (`other_act`, controls). Questions answered: D061 'специјално образовање' uses D059 'одговарајуће образовање' (harmless);
  D064 'Наставни план и програм' (čl. 66 st. 2: regular teaching 'у којем је постигнут одличан успјех', additional teaching,
  free activities, competition results) collides with the abbreviation of čl. 33 st. 1 (the curriculum adopted by the
  Ministry) if both governed the whole act, but čl. 66 st. 2 explains the words of čl. 66 st. 1 for the special diploma
  and the act suggests that local reading; not a defect. čl. 5 st. 1 'школски обвезник' and čl. 6 st. 2 agree (both
  1 September); čl. 5 st. 7 'полазник' agrees with adult law čl. 27 st. 2; čl. 6 st. 1 'дијете' as framework čl. 16 st. 6.
- **gap**: express domain čl. 1 st. 1 "Овим законом уређује се обављање дјелатности основног одгоја и образовања,
  оснивање, организација и финансирање основне школе, права и обавезе ученика и њихових родитеља-старатеља, управне
  структуре основних школа и процедуре избора наставника и других запосленика у школи, статус наставника и других
  запосленика школе, стручни развој и надзор над радом наставника …". Found C3 (status of employees). The progression
  hole (section 4) is not claimed (bylaw not in corpus).
- **temporal_scope**: one consolidated version (10/20 with 8/21, 11/21, 22/21, 5/22, 10/22, 11/22, 12/23, 5/25 and the
  judgments U-31/21, U-25/22 applied); all provisions read govern together. C4 is an amendment-scope pair inside one
  version (5/25 replaced čl. 40 st. 2 and left čl. 134 item б). Transitional articles čl. 136–152 spent except the
  carry-overs čl. 139 st. 1, 140, 146 (no collision). čl. 153 (6/20 from 2019/2020) and adult-law čl. 61 discussed above.
  No dates of 5/25 are in corpus; a dated module would need the issue.
- **joint_compliance**: čl. 104 st. 1, 3, 4 (three members: founder/local community, staff, parent; exclusions) consistent
  in count; st. 5 (national structure) and st. 6 ('у правилу', gender) open or soft: unsupported. Against framework čl. 51
  st. 3–4 as in section 3. čl. 49 st. 5–6, 8 and čl. 121 (commissions, councils) fix no counts. čl. 118 st. 4 'у највећој
  могућој мјери' (soft).

## 6. Mechanical, not recorded

- čl. 150 → čl. 14 st. 4 tač. б (no items since 8/21; LINT from MH-166).
- čl. 141 st. 8 → čl. 82 st. (9) (Programme now st. 10); čl. 138 st. 2 → čl. 82 st. (7), (11) (now st. 7 instruction,
  st. 12 regulation); čl. 138 st. 1 → čl. 105 st. (4) (no regulation) and čl. 83 st. 1 (minister, not Ministry).
- čl. 114 st. 3 'услови за разрјешење из става (1)' (grounds in čl. 113).
- čl. 55 'посебних програма из члана 51'.
- čl. 134 item б's description left from the base text (also C4).
- Printing slips: 'Владе Канона' (čl. 95 st. 2); 'одуку/Одуку/одуке/Одука' (čl. 67 st. 5, 86 st. 1, 108 st. 13, 122 st. 3
  tač. а); 'интерено' (čl. 111 st. 1 tač. ф); full stops inside lists (čl. 105 st. 1 item х, čl. 122 st. 3 item у, čl. 134
  st. 1 item h); 'образовим' (čl. 53 st. 6, čl. 54); no comma after 'библиотекар' (čl. 5 st. 10, as printed).
- 5/25 čl. 18 and 24 delete čl. 104a and 114a already annulled by U-25/22 (9/23).

## 7. Coverage

Every entry of the act was read in full: 166 entries, čl. 1–156 and the ten lettered articles; čl. 104a and 114a are
empty (annulled by U-25/22, kept with their titles). The whole state framework law (čl. 1–61) was read. Not readable in
corpus: the amending laws' own transitional and final articles (listed above), the Pedagoški standardi i normativi
(čl. 14 st. 2), the minister's regulations on progression, enrolment and employment, the collective agreement, and the
dates of publication and entry into force of 8/21 … 5/25 (meta.json gives none). Ambiguous provisions: čl. 82a st. 1 (the
inverted exception), čl. 21 st. 3 ('односно школу која је најближа'), čl. 87 st. 3 (whether 'запосленик школе' is limited
to st. 1 persons; the hole of C3 exists either way), adult-law čl. 61 (which primary law and day).


## Parent session's decisions (MH-167)

Reread against the articles. Recorded: C1 as **BIH-0658**, C2 as **BIH-0659**. Dropped: C3 (exactly three months is left
to the Zakon o radu čl. 96 st. 1 tač. b, a power to dismiss a worker unable to work, which defects.md counts as an
outcome; the same hole in preschool čl. 57a was searched on a grid, `tk-pou-57a`, and read the same way); C4 and C5 (the
fines of čl. 134 st. 1 tač. б and а are read through the provisions they cite, čl. 40 st. 2 and čl. 39, which carry the
90 % permission and the make-up exception; item б's words do not clearly reach a school that realised 90 % of the
contents, unlike BIH-0124's express 'in the same or a higher amount').
