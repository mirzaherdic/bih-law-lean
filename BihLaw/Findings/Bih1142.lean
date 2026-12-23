import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1142: educators in kindergartens of Hercegovačko-neretvanski kanton: viša education suffices (Zakon o predškolskom odgoju čl. 28 st. 2 tač. 1) vs educators working with children must have higher (visoka) education in preschool education (state Okvirni zakon o predškolskom odgoju i obrazovanju čl. 54 st. 1)

Formalized in MH-930, the shape of the certified BIH-0263 (Unsko-sanski kanton).

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 54 st. 1:
'Stupanjem na snagu ovog zakona, odgajatelji koji rade s djecom u odgojno-obrazovnom procesu moraju imati visoku stručnu
spremu u oblasti predškolskog odgoja.' st. 2: 'Odgajatelji koji imaju više od 20 godina staža sa višom i srednjom školskom
spremom mogu ostati u odgojno-obrazovnom procesu do odlaska u penziju.' st. 3: 'Prijelazni period za zaposlene s
neodgovarajućom stručnom spremom regulira se zakonom koji utvrde nadležne obrazovne vlasti.'

Zakon o predškolskom odgoju (Narodne novine Hercegovačko-neretvanske županije 5/00), čl. 28 st. 1: 'U dječjem vrtiću na
poslovima njege, odgoja i naobrazbe, … mogu raditi djelatnici koji pored općih uvjeta utvrđenih zakonom imaju odgovarajuću
stručnu spremu i položen stručni ispit.' st. 2: 'Djelatnici dječjeg vrtića iz stavka 1. ovoga članka su: 1. odgojitelji s
višom stručnom spremom za rad s djecom od navršene,u pravilu, jedne (1) godine života do polaska u školu, 2. odgojitelji s
visokom stručnom spremom za rad s djecom koja imaju teškoće u psiho-fizičkom razvoju, …'. st. 3: 'Vrstu i stupanj stručne
spreme odgojitelja, … propisuje Ministarstvo posebnim propisom.'

Modelling choices.
* Situation: an educator in a kindergarten of the canton. Conduct: whether she works with the children (`Bool`).
* 'Visoka stručna sprema' in framework čl. 54 st. 1 excludes 'viša': st. 2 lets only educators with more than 20 years of
  service 'sa višom i srednjom školskom spremom' stay. Čl. 28 st. 2 itself tells the two apart (items 1 and 2).
* Item 1 does not require visoka education and names no ceiling; only the viša case is encoded, which narrows the
  cantonal norm.
* Čl. 28 st. 3: the Ministry's regulation (not in corpus) is a condition, `meetsMinistryRule`. It may add the branch of
  study; a regulation cannot take away the level st. 2 item 1 of the law accepts. If one did, no educator with viša would
  meet it and the finding would be without a case.
* Framework st. 2 is an `Exception`; st. 3 has two readings (BIH-0347, BIH-0561, BIH-0263): the transition of staff in post
  in 2007, or any period a cantonal law gives to qualify. The conflict holds on both: the cantonal law gives an educator
  hired under čl. 28 no period. Čl. 81 to 83 (staff in post in 2000, five years to qualify) do not concern the witness.
* Binding force: framework čl. 3 (the cantons' education authorities and the registered institutions 'obavezni su
  primjenjivati i poštivati principe i norme utvrđene ovim zakonom'), čl. 51 (cantonal laws to be aligned within six
  months), čl. 1 st. 2. No provision in corpus ranks the framework law above cantonal law; whether the State could bind
  the cantons in preschool education is a constitutional question this module does not decide. No clause of either act
  orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1142

/-- The level of a qualification. -/
inductive Level where
  /-- 'viša stručna sprema' (two-year post-secondary). -/
  | visa
  /-- 'visoka stručna sprema'. -/
  | visoka
  /-- Secondary or none. -/
  | other
  deriving Repr, DecidableEq

/-- An educator in a kindergarten of Hercegovačko-neretvanski kanton. -/
structure Educator where
  level : Level
  /-- The qualification is in preschool education ('u oblasti predškolskog odgoja'). -/
  preschoolBranch : Bool
  /-- She meets the general conditions set by law (HNK čl. 28 st. 1). -/
  generalConditions : Bool
  /-- She has passed the professional examination (HNK čl. 28 st. 1). -/
  professionalExam : Bool
  /-- She meets the Ministry's regulation on the kind and level of education (HNK čl. 28 st. 3). -/
  meetsMinistryRule : Bool
  /-- Her group is of children with difficulties in development (HNK čl. 28 st. 2 item 2). -/
  groupWithDifficulties : Bool
  /-- Years of service. -/
  serviceYears : Nat
  /-- She was in post when the framework law entered into force (2007). -/
  inPostAtFrameworkEntry : Bool
  /-- A cantonal law gives her a period to obtain the required qualification. -/
  cantonalPeriodToQualify : Bool
  deriving Repr

/-- The two readings of framework čl. 54 st. 3. -/
inductive Reading where
  /-- The transition for staff in post when the framework law entered into force. -/
  | transitional
  /-- Any period a cantonal law gives an employee to qualify. -/
  | anyPeriod
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
    act := "Zakon o predškolskom odgoju",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 5/00",
    article := article }

/-- Framework čl. 54 st. 2: 'Odgajatelji koji imaju više od 20 godina staža sa višom i srednjom školskom spremom mogu
ostati u odgojno-obrazovnom procesu do odlaska u penziju.' -/
def longService : Exception Educator :=
  { source := frameworkSource "čl. 54 st. 2"
    holds := fun e => 20 < e.serviceYears ∧ e.level ≠ .visoka }

/-- Framework čl. 54 st. 3: 'Prijelazni period za zaposlene s neodgovarajućom stručnom spremom regulira se zakonom koji
utvrde nadležne obrazovne vlasti.' -/
def transition : Reading → Exception Educator
  | .transitional =>
    { source := frameworkSource "čl. 54 st. 3"
      holds := fun e => e.inPostAtFrameworkEntry = true ∧ e.cantonalPeriodToQualify = true }
  | .anyPeriod =>
    { source := frameworkSource "čl. 54 st. 3"
      holds := fun e => e.cantonalPeriodToQualify = true }

/-- Framework čl. 54 st. 1: '… odgajatelji koji rade s djecom u odgojno-obrazovnom procesu moraju imati visoku stručnu
spremu u oblasti predškolskog odgoja.'

Conditions encoded: every educator. Compliant: she does not work with the children, or has higher (visoka) education in
preschool education. Exceptions: st. 2, and st. 3 on the reading `r`. -/
def frameworkQualification (r : Reading) : Norm Educator Bool :=
  { source := frameworkSource "čl. 54 st. 1"
    scope := fun _ => True
    exceptions := [longService, transition r]
    deontic := .duty fun e works => works = true → e.level = .visoka ∧ e.preschoolBranch = true }

/-- HNK čl. 28 st. 2 tač. 1, with st. 1 ('mogu raditi') and st. 3: 'odgojitelji s višom stručnom spremom za rad s djecom od
navršene,u pravilu, jedne (1) godine života do polaska u školu'.

Conditions encoded: viša education, the general conditions, the professional examination, the Ministry's regulation, and
a group that is not of children with difficulties in development (item 2 asks visoka there). Allowed: she works with the
children. -/
def cantonEducator : Norm Educator Bool :=
  { source := cantonSource "čl. 28 st. 2 tač. 1"
    scope := fun e => e.level = .visa ∧ e.generalConditions = true ∧ e.professionalExam = true ∧
      e.meetsMinistryRule = true ∧ e.groupWithDifficulties = false
    deontic := .permission fun _ works => works = true }

/-- Witness: in 2026 a municipal kindergarten employs an educator with viša education in preschool education, five years of
service and the professional examination; she was not in post in 2007 and no cantonal law gives her a period to
qualify. She leads a regular group. -/
def witness : Educator :=
  { level := .visa, preschoolBranch := true, generalConditions := true, professionalExam := true,
    meetsMinistryRule := true, groupWithDifficulties := false, serviceYears := 5,
    inPostAtFrameworkEntry := false, cantonalPeriodToQualify := false }

theorem framework_applies (r : Reading) : (frameworkQualification r).applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp only [frameworkQualification, List.mem_cons, List.mem_nil_iff, or_false] at he
  rcases he with rfl | rfl
  · simp [longService, witness]
  · cases r <;> simp [transition, witness]

theorem canton_applies : cantonEducator.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩

/-- On either reading of framework st. 3 both norms govern the witness: the cantonal law lets an educator with viša
education work with the children, the framework law requires visoka. She has five years of service and no period to
qualify. Different legal orders and no deferring clause: genuine. -/
theorem conflict_anyReading (r : Reading) : GenuineConflict (frameworkQualification r) cantonEducator :=
  ⟨witness, ⟨framework_applies r, canton_applies, ⟨true, rfl, fun h => Level.noConfusion (h rfl).1⟩⟩,
    unsettled_of_order_ne (by cases r <;> decide) (fun h => h) (fun h => h)⟩

/-- The conflict on the reading of BIH-0347 and BIH-0263. -/
theorem conflict : GenuineConflict (frameworkQualification .transitional) cantonEducator :=
  conflict_anyReading .transitional

/-- Control: with more than twenty years of service framework st. 2 lets her stay. -/
theorem no_collision_longService (r : Reading) :
    ¬ Collide (frameworkQualification r) cantonEducator { witness with serviceYears := 21 } :=
  not_collide_of_defeated_left ⟨longService, by simp [frameworkQualification], by decide, by decide⟩

end BihLaw.Findings.Bih1142
