import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1182: educators in kindergartens of Zapadnohercegovački kanton: viša education is the required level (Zakon o predškolskom odgoju i naobrazbi čl. 23 st. 1–2) vs educators working with children must have higher (visoka) education in preschool education (state Okvirni zakon o predškolskom odgoju i obrazovanju čl. 54 st. 1)

Formalized in MH-943, the shape of the certified BIH-0263 (Unsko-sanski kanton).

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 54 st. 1:
'Stupanjem na snagu ovog zakona, odgajatelji koji rade s djecom u odgojno-obrazovnom procesu moraju imati visoku stručnu
spremu u oblasti predškolskog odgoja.' st. 2: 'Odgajatelji koji imaju više od 20 godina staža sa višom i srednjom školskom
spremom mogu ostati u odgojno-obrazovnom procesu do odlaska u penziju.' st. 3: 'Prijelazni period za zaposlene s
neodgovarajućom stručnom spremom regulira se zakonom koji utvrde nadležne obrazovne vlasti.'

Zakon o predškolskom odgoju i naobrazbi (Narodne novine Županije Zapadnohercegovačke 7/98; paragraphs counted by
position), čl. 23 st. 1: 'U dječjem vrtiću na poslovima njege, odgoja i naobrazbe, … mogu raditi stručni djelatnici koji
imaju stručnu spremu propisanu ovim Zakonom i propisom donesenim na temelju ovoga Zakona, položen stručni ispit te koji
imaju utvrđenu zdravstvenu sposobnost za obavljanje tih poslova.' st. 2: 'Stručni djelatnici dječjeg vrtića iz stavka 1.
ovoga članka su: - odgojitelji djece od prve godine do polaska u osnovnu školu s višom stručnom spremom, … - učitelji i
odgojitelji za kraće programe s višom ili visokom stručnom spremom.' st. 3: 'Vrstu stručne spreme iz stavka 2. ovoga
članka te vrstu i stupanj stručne spreme ostalih djelatnika u vrtiću utvrđuje ministar.'

Modelling choices.
* Situation: an educator in a kindergarten of the canton. Conduct: whether she works with the children (`Bool`).
* 'Visoka stručna sprema' in framework čl. 54 st. 1 excludes 'viša': st. 2 lets only educators with more than 20 years of
  service 'sa višom i srednjom školskom spremom' stay. Čl. 23 st. 2 itself tells the two apart (third indent).
* Only the viša case of the first indent is encoded. Whether an educator with visoka education meets it is left open;
  nothing rests on it. The third indent (shorter programmes) has the same level and is not encoded.
* Čl. 23 st. 3: for the staff of st. 2 the minister sets only the kind ('vrstu') of education; kind and level ('vrstu i
  stupanj') only for other staff. So a regulation cannot raise the level, and the kind is a condition
  (`meetsMinisterRule`). The regulation is not in corpus.
* Framework st. 2 is an `Exception`; st. 3 has two readings, as in BIH-0263: the transition of staff in post in 2007, or
  any period a cantonal law gives to qualify. The conflict holds on both: čl. 23 gives no period. Čl. 50 (staff in post
  in 1998) does not concern the witness.
* Binding force: framework čl. 3 (the cantons' education authorities and the registered institutions 'obavezni su
  primjenjivati i poštivati principe i norme utvrđene ovim zakonom'), čl. 51 (cantonal laws to be aligned within six
  months), čl. 1 st. 2. No provision in corpus ranks the framework law above cantonal law; whether the State could bind
  the cantons in preschool education is a constitutional question this module does not decide. No clause of either act
  orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1182

/-- The level of a qualification. -/
inductive Level where
  /-- 'viša stručna sprema' (two-year post-secondary). -/
  | visa
  /-- 'visoka stručna sprema'. -/
  | visoka
  /-- Secondary or none. -/
  | other
  deriving Repr, DecidableEq

/-- An educator in a kindergarten of Zapadnohercegovački kanton. -/
structure Educator where
  level : Level
  /-- The qualification is in preschool education ('u oblasti predškolskog odgoja'). -/
  preschoolBranch : Bool
  /-- She has passed the professional examination (ZZH čl. 23 st. 1). -/
  professionalExam : Bool
  /-- Established fitness for the work (ZZH čl. 23 st. 1). -/
  healthFit : Bool
  /-- Her education is of the kind the minister has set (ZZH čl. 23 st. 3). -/
  meetsMinisterRule : Bool
  /-- Convicted of an offence of ZZH čl. 24, or barred from the work. -/
  barred : Bool
  /-- The children of her group are from one year old up to school age (ZZH čl. 23 st. 2, first indent). -/
  childrenOneToSchool : Bool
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
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o predškolskom odgoju i naobrazbi",
    gazette := "Narodne novine Županije Zapadnohercegovačke 7/98",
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

/-- ZZH čl. 23 st. 2, first indent, with st. 1 ('mogu raditi stručni djelatnici koji imaju stručnu spremu propisanu ovim
Zakonom i propisom donesenim na temelju ovoga Zakona, položen stručni ispit te koji imaju utvrđenu zdravstvenu
sposobnost'), st. 3 and čl. 24: 'odgojitelji djece od prve godine do polaska u osnovnu školu s višom stručnom spremom'.

Conditions encoded: viša education of the kind the minister has set, the professional examination, fitness, no bar of
čl. 24, and children from one year old to school age. Allowed: she works with the children. -/
def cantonEducator : Norm Educator Bool :=
  { source := cantonSource "čl. 23 st. 2"
    scope := fun e => e.level = .visa ∧ e.meetsMinisterRule = true ∧ e.professionalExam = true ∧
      e.healthFit = true ∧ e.barred = false ∧ e.childrenOneToSchool = true
    deontic := .permission fun _ works => works = true }

/-- Witness: in 2026 a municipal kindergarten in Ljubuški employs a fit educator with viša education in preschool
education, five years of service and the professional examination; she was not in post in 2007 and no cantonal law gives
her a period to qualify. She leads a group of four-year-olds. -/
def witness : Educator :=
  { level := .visa, preschoolBranch := true, professionalExam := true, healthFit := true,
    meetsMinisterRule := true, barred := false, childrenOneToSchool := true, serviceYears := 5,
    inPostAtFrameworkEntry := false, cantonalPeriodToQualify := false }

theorem framework_applies (r : Reading) : (frameworkQualification r).applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp only [frameworkQualification, List.mem_cons, List.mem_nil_iff, or_false] at he
  rcases he with rfl | rfl
  · simp [longService, witness]
  · cases r <;> simp [transition, witness]

theorem canton_applies : cantonEducator.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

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

/-- Control: an educator with visoka education in preschool education meets the framework norm, whatever the canton's. -/
theorem no_collision_visoka (r : Reading) :
    ¬ Collide (frameworkQualification r) cantonEducator { witness with level := .visoka } := by
  intro ⟨_, _, _, _, h⟩
  exact h (fun _ => ⟨rfl, rfl⟩)

end BihLaw.Findings.Bih1182
