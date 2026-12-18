import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0320, cross-check (MH-592)

Second formalization, written without reading `BihLaw.Findings.Bih0320` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Law.** Zakon o srednjem obrazovanju i vaspitanju (Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23,
59/26):

* čl. 104 st. 1: the special conditions of a teacher: "1) ima završen najmanje prvi ciklus studijskog programa u
  četvorogodišnjem trajanju, sa ostvarenih najmanje 240 ECTS bodova ili ekvivalent …, 2) ima ljekarsko uvjerenje
  …, 3) ima položen stručni ispit za rad u nastavi, osim ako se javni konkurs raspisuje za prijem pripravnika."
* čl. 104 st. 4: "Izuzetno od stava 1. tačka 1) ovog člana, poslove nastavnika praktične nastave mogu izvoditi i
  lica sa drugim stepenom stručne spreme, u skladu sa pravilnikom kojim se definišu stručni profili i zvanja
  nastavnika i stručnih saradnika."
* čl. 105 st. 1–3: the coordinator of practical training is a professional associate who must have the 240-ECTS
  first cycle (st. 2 tač. 1), the professional exam and the medical certificate; st. 3: "Izuzetno od uslova iz
  stava 2. tačka 1) ovog člana, poslove koordinatora praktične nastave može izvoditi lice sa drugim stepenom
  stručne spreme, u skladu sa pravilnikom kojim se propisuju stručni profili i zvanja nastavnika i stručnih
  saradnika."
* čl. 175: "Do donošenja propisa iz čl. 172, 173. i 174. ovog zakona, primjenjivaće se podzakonski propisi
  doneseni na osnovu Zakona o srednjem obrazovanju i vaspitanju (… 74/08, 106/09, 104/11 i 33/14), koji nisu u
  suprotnosti sa odredbama ovog zakona." The profiles rulebook for technical and vocational schools is one of
  those of čl. 173 (tač. 16, čl. 104 st. 12); none has been made (the corpus notes of the rulebook below), so the
  rulebook made under the earlier law applies.

**Profiles rulebook.** Правилник о врсти стручне спреме наставника и стручних сарадника у средњим техничким и
средњим стручним школама (Službeni glasnik Republike Srpske 29/12, 80/14, 83/15): čl. 9 (for occupations in
mechanical engineering and metalworking, the subjects are taught by teachers with the qualifications of Prilog 5);
Prilog 5, for the occupations "АУТОМЕХАНИЧАР, БРАВАР, …", subject "Практична настава": besides graduate engineers,
"- пети степен стручне спреме – ауто-механичар, бравар, варилац, …" in the first grade, and "У другом и трећем
разреду … За занимање бравар: - пети степен стручне спреме - бравар". Čl. 5 tač. д 3): the coordinator of practical
training may be a "верификовани наставник практичне наставе за одређену струку из које се пракса обавља".

*Reading.* A master locksmith with the fifth level of qualification (secondary, not a 240-ECTS first cycle or its
equivalent) may hold a post of practical-training teacher for locksmiths: čl. 104 st. 4 lifts tač. 1 of st. 1 for
the persons the profiles rulebook names, and Prilog 5 names this one.

**Bylaw.** Правилник о поступку за пријем у радни однос у средњој школи и начину бодовања критеријума за пријем
(Službeni glasnik Republike Srpske 24/19; under Zakon čl. 108 st. 5). Čl. 1: hiring in public secondary schools;
čl. 2: teachers, professional associates, secretaries, accountants.

* čl. 6 st. 1: "Уз потписану пријаву и документацију из члана 5. овог правилника, потребно је доставити
  документацију на основу које се доказује испуњеност посебних услова …"
* čl. 6 st. 2: "Документација из става 1. овог члана подразумијева: 1) овјерену фото-копију дипломе о завршеном
  првом циклусу студијског програма у четверогодишњем трајању са најмање остварених 240 ECTS бодова у којој је
  наведено стручно звање у одређеној области или еквивалент, …"
* čl. 7 st. 3: "Неблаговремене и непотпуне пријаве кандидата на јавни конкурс Комисија не разматра, … а након
  тога предлаже директору школе доношење закључка којим се пријава одбацује."

*Reading.* St. 2 lists the documentation; tač. 1 carries no condition, while tač. 2–4 and 7–10 are each limited to
some candidates ('уколико …', 'које је дужан доставити кандидат …'). Read literally, every application must include
the 240-ECTS diploma, and an application without it is incomplete and rejected. A purposive reading (st. 1:
documentation proving *the* special conditions, which for a practical-training teacher are those of čl. 104 st. 4)
would spare such a candidate; the rulebook's words do not say so, and this module follows the literal reading the
claim states.

**Conduct.** Whether the public school considers the application and admits the candidate to the selection (and so
may hire the candidate).
-/

namespace BihLaw.Findings.Bih0320CrossCheck

open BihLaw

/-- The post the competition is for (Zakon čl. 102, čl. 105 st. 1). -/
inductive Post where
  | teacher
  | practicalTeacher
  | practicalCoordinator
  | otherAssociate
  deriving Repr, DecidableEq

/-- The candidate's qualification. -/
inductive Qualification where
  /-- a four-year first cycle with at least 240 ECTS, or its equivalent (čl. 104 st. 1 tač. 1) -/
  | firstCycle240
  /-- the fifth level of qualification in the occupation the practical training is for (Prilog 5) -/
  | fifthLevelInOccupation
  /-- a lower qualification the profiles rulebook does not name -/
  | otherLower
  deriving Repr, DecidableEq

structure Situation where
  /-- a public secondary technical or vocational school in the RS (Pravilnik o prijemu čl. 1) -/
  rsPublicVocational : Bool
  post : Post
  /-- the practical training is for the locksmith (bravar) occupation, second or third grade (Prilog 5) -/
  locksmithPractice : Bool
  qualification : Qualification
  /-- the candidate is a verified practical-training teacher for that field (profiles rulebook čl. 5 tač. д 3) -/
  verifiedPracticalTeacher : Bool
  /-- meets the general conditions of the labour law -/
  labourLawConditions : Bool
  /-- medical certificate (čl. 104 st. 1 tač. 2; čl. 105 st. 2 tač. 3) -/
  medicalCertificate : Bool
  /-- professional exam (čl. 104 st. 1 tač. 3; čl. 105 st. 2 tač. 2) -/
  professionalExam : Bool
  /-- not barred by Zakon čl. 102 st. 4 -/
  criminalBar : Bool
  /-- the application includes a certified copy of a 240-ECTS first-cycle diploma or its equivalent -/
  diplomaEnclosed : Bool
  deriving Repr, DecidableEq

structure Conduct where
  /-- the school considers the application and admits the candidate to the selection (and may hire) -/
  admitted : Bool
  deriving Repr, DecidableEq

def zsov (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку за пријем у радни однос у средњој школи и начину бодовања критеријума за пријем",
    gazette := "Službeni glasnik Republike Srpske 24/19", article }

/-- Zakon čl. 102 st. 4. -/
def criminalException : Exception Situation :=
  { source := zsov "čl. 102 st. 4", holds := fun s => s.criminalBar = true }

/-- The qualification a practical-training post requires under čl. 104 st. 1 tač. 1 as lifted by st. 4 (and
čl. 105 st. 2 tač. 1 as lifted by st. 3), read with Prilog 5: the first cycle, or for locksmith practice the fifth
level in the occupation. -/
def qualifiedForPractice (s : Situation) : Prop :=
  s.qualification = .firstCycle240 ∨
    (s.locksmithPractice = true ∧ s.qualification = .fifthLevelInOccupation)

/-- Zakon čl. 104 st. 1 with st. 4, read with the profiles rulebook čl. 9 and Prilog 5 (applied under čl. 175).
Conditions: a practical-training teacher's post in an RS technical or vocational school; the labour law's general
conditions; the qualification of st. 1 tač. 1 or the other level the profiles rulebook names; the medical
certificate; the professional exam. Exception: čl. 102 st. 4. Permission: the person may hold the post, so the
school may admit and hire. -/
def lawPracticalTeacher : Norm Situation Conduct :=
  { source := zsov "čl. 104 st. 4",
    scope := fun s =>
      s.rsPublicVocational = true ∧ s.post = .practicalTeacher ∧ s.labourLawConditions = true ∧
      qualifiedForPractice s ∧ s.medicalCertificate = true ∧ s.professionalExam = true,
    exceptions := [criminalException],
    deontic := .permission fun _ c => c.admitted = true }

/-- Zakon čl. 105 st. 2–3, read with the profiles rulebook čl. 5 tač. д 3). Conditions: a coordinator's post of
practical training; the labour law's general conditions; the first cycle, or another level when the candidate is a
verified practical-training teacher of the field; the professional exam; the medical certificate. Exception:
čl. 102 st. 4. Permission: the person may hold the post. -/
def lawCoordinator : Norm Situation Conduct :=
  { source := zsov "čl. 105 st. 3",
    scope := fun s =>
      s.rsPublicVocational = true ∧ s.post = .practicalCoordinator ∧ s.labourLawConditions = true ∧
      (s.qualification = .firstCycle240 ∨ (s.verifiedPracticalTeacher = true ∧ qualifiedForPractice s)) ∧
      s.medicalCertificate = true ∧ s.professionalExam = true,
    exceptions := [criminalException],
    deontic := .permission fun _ c => c.admitted = true }

/-- Pravilnik o prijemu čl. 6 st. 1–2 tač. 1 with čl. 7 st. 3 (and čl. 1, čl. 2). Conditions: a public competition
of an RS public secondary school (any post of čl. 2: tač. 1 names none); the application does not include the
240-ECTS diploma (or its equivalent). The situation type keeps only technical and vocational schools, for both norms
alike. Duty: the application is not considered; the candidate is not admitted. -/
def bylawDiploma : Norm Situation Conduct :=
  { source := pravilnik "čl. 6 st. 2 tač. 1",
    scope := fun s => s.rsPublicVocational = true ∧ s.diplomaEnclosed = false,
    deontic := .duty fun _ c => c.admitted = false }

/-- A master locksmith (fifth level, locksmith) with no first-cycle diploma, with the medical certificate and the
professional exam and no criminal bar, applying for a post of practical-training teacher for locksmiths (second and
third grade) at an RS public vocational school. The application cannot include a 240-ECTS diploma. -/
def witness : Situation :=
  { rsPublicVocational := true, post := .practicalTeacher, locksmithPractice := true,
    qualification := .fifthLevelInOccupation, verifiedPracticalTeacher := false, labourLawConditions := true,
    medicalCertificate := true, professionalExam := true, criminalBar := false, diplomaEnclosed := false }

theorem law_applies : lawPracticalTeacher.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, Or.inr ⟨rfl, rfl⟩, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [lawPracticalTeacher, List.mem_singleton] at he
  subst he
  simp [criminalException, witness]

theorem bylaw_applies : bylawDiploma.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

theorem clash : Deontic.Clash lawPracticalTeacher.deontic bylawDiploma.deontic witness :=
  ⟨⟨true⟩, rfl, by decide⟩

theorem unsettled :
    ¬ Settled lawPracticalTeacher bylawDiploma ∧ ¬ Settled bylawDiploma lawPracticalTeacher :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: a master locksmith with the fifth level of qualification, whom Prilog 5 of the profiles rulebook
names for practical training of locksmiths, applies for a practical-training teacher's post. The law lets such a
person hold the post in derogation from the 240-ECTS condition (čl. 104 st. 4); the hiring rulebook requires every
application to include the 240-ECTS diploma and rejects an incomplete one (čl. 6 st. 2 tač. 1, čl. 7 st. 3).
Admitting the candidate breaks the rulebook; rejecting denies what the law allows. A law and its bylaw, neither
yielding: genuine. -/
theorem conflict : GenuineConflict lawPracticalTeacher bylawDiploma :=
  ⟨witness, ⟨law_applies, bylaw_applies, clash⟩, unsettled⟩

/-- The same master locksmith, now a verified practical-training teacher, applying for the coordinator's post. -/
def witnessCoordinator : Situation :=
  { witness with post := .practicalCoordinator, verifiedPracticalTeacher := true }

/-- The coordinator's post (čl. 105 st. 3 with čl. 5 tač. д 3) of the profiles rulebook) collides the same way. -/
theorem conflict_coordinator : GenuineConflict lawCoordinator bylawDiploma := by
  refine ⟨witnessCoordinator, ⟨⟨⟨rfl, rfl, rfl, Or.inr ⟨rfl, Or.inr ⟨rfl, rfl⟩⟩, rfl, rfl⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨⟨true⟩, rfl, by decide⟩⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro e he
  simp only [lawCoordinator, List.mem_singleton] at he
  subst he
  simp [criminalException, witnessCoordinator, witness]

/-- Control: a candidate with a lower qualification the profiles rulebook does not name is outside the law's
permission. -/
theorem no_collision_unnamed_qualification :
    ¬ Collide lawPracticalTeacher bylawDiploma { witness with qualification := .otherLower } := by
  intro ⟨ha, _, _⟩
  rcases ha.1.2.2.2.1 with h | ⟨_, h⟩ <;> exact absurd h (by decide)

/-- Control: a candidate who encloses the diploma is outside the rulebook's rejection. -/
theorem no_collision_diploma_enclosed :
    ¬ Collide lawPracticalTeacher bylawDiploma
      { witness with qualification := .firstCycle240, diplomaEnclosed := true } := by
  intro ⟨_, hb, _⟩
  exact absurd hb.1.2 (by decide)

end BihLaw.Findings.Bih0320CrossCheck
