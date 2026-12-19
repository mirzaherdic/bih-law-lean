import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0263: educators in preschool institutions of Unsko-sanski kanton: a VI-level (viša) qualification of a teaching branch suffices (USK Zakon o predškolskom odgoju i obrazovanju čl. 41 st. 2, with čl. 48 st. 4) vs educators working with children must have higher (visoka) education in preschool education (state Okvirni zakon o predškolskom odgoju i obrazovanju čl. 54 st. 1)

Formalized in MH-635, the shape of the certified BIH-0347 (Republika Srpska) and BIH-0561 (Županija Posavska).

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 54 (title
'Prijelazni period za uspostavljanje stručnih standarda') st. 1: 'Stupanjem na snagu ovog zakona, odgajatelji koji rade s
djecom u odgojno-obrazovnom procesu moraju imati visoku stručnu spremu u oblasti predškolskog odgoja.' st. 2:
'Odgajatelji koji imaju više od 20 godina staža sa višom i srednjom školskom spremom mogu ostati u odgojno-obrazovnom
procesu do odlaska u penziju.' st. 3: 'Prijelazni period za zaposlene s neodgovarajućom stručnom spremom regulira se
zakonom koji utvrde nadležne obrazovne vlasti.' čl. 3 binds the cantons' education authorities and the registered
institutions; čl. 51: cantonal laws to be aligned within six months; čl. 53 st. 2: private institutions too.

Zakon o predškolskom odgoju i obrazovanju (Službeni glasnik Unsko-sanskog kantona 5/26), čl. 41 st. 2: 'Radno mjesto
odgajatelja u predškolskoj ustanovi može imati osoba koja, uz opće uvjete propisane ovim Zakonom, ima višu (VI) ili
visoku školsku spremu (VII) nastavničkog smjera, odnosno osoba sa završenim I, II i III ciklusom bolonjskog
visokoobrazovnog procesa ili ekvivalent na nastavničkom fakultetu - smjer odgajatelj.' čl. 48 st. 4: 'Poslove odgajatelja
u predškolskoj ustanovi mogu obavljati lica koja, pored općih uvjeta u pogledu stručne spreme, imaju završen VI ili VII
stepen stručne spreme, …'. čl. 42 st. 1: the general conditions (tač. c: 'odgovarajuću diplomu, odnosno stepen stručne
spreme utvrđen ovim Zakonom ili Pedagoškim standardima i normativima'). The Pedagoški standardi i normativi za
predškolski odgoj i obrazovanje (27/18, 31/21, 26/22, 25/25), kept in application by čl. 96 st. 2, čl. X st. 4 tač. b:
'Završeno više obrazovanje, usmjerenje predškolski odgoj i obrazovanje.' So the cantonal law and its standards both take a
VI-level (viša) qualification in preschool education.

Modelling choices.
* Situation: a person on an educator's post in a preschool institution of the canton: the level of her qualification
  (`viša`: VI, a two-year post-secondary school; `visoka`: VII or a completed Bologna cycle; `other`), whether it is of a
  teaching branch (nastavnički smjer) and whether in preschool education, the general conditions of čl. 42 st. 1, her
  years of service, whether she was in post when the framework law entered into force (2007), and whether a cantonal
  law gives her a period to obtain the qualification. How Bologna degrees are classed does not matter: the witness's
  qualification is VI.
* Conduct: whether she is employed on the post and works with the children (`Bool`).
* 'Visoka stručna sprema' in framework čl. 54 st. 1 excludes 'viša' (VI): st. 2 lets only educators with more than 20
  years 'sa višom i srednjom školskom spremom' stay, which would say nothing if VI met st. 1. A preschool-education
  branch of a pedagogical academy is a teaching branch (čl. 41 st. 2 names 'nastavnički fakultet - smjer odgajatelj' as
  one); the witness has both.
* Framework st. 2 is an `Exception` (more than 20 years of service with a VI or lower qualification). Framework st. 3
  has two readings (BIH-0347, BIH-0561): the transition for staff in post when the framework entered into force
  (`.transitional`), or any period a cantonal law gives an employee to qualify (`.anyPeriod`). The witness, newly employed
  in 2026 as a qualified educator under the cantonal law, falls under neither: the cantonal law gives her no period to
  qualify, so the conflict holds on both readings (`conflict_anyReading`).
* The candidate first claimed that čl. 48 st. 4 allows a degree of any field; BIH-0264 (MH-630) rejected that reading
  ('pored općih uvjeta u pogledu stručne spreme' requires the appropriate diploma). This module does not rest on it: the
  witness meets čl. 41 st. 2, čl. 48 st. 4 and the standards alike.
* Binding force: framework čl. 3, čl. 51; USK čl. 48 st. 1 itself takes the educators' profile from the framework law
  ('Profil za obavljanje dužnosti odgajatelja definiran je Okvirnim zakonom o predškolskom odgoju i obrazovanju u
  BiH'). No provision in corpus ranks the framework law above cantonal law; whether the State could bind the cantons in
  preschool education is a constitutional question this module does not decide. No clause of either act orders the
  norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0263

/-- The level of a qualification. -/
inductive Level where
  /-- VI, 'viša školska / stručna sprema'. -/
  | visa
  /-- VII, 'visoka školska / stručna sprema', or a completed Bologna cycle. -/
  | visoka
  /-- Secondary or none. -/
  | other
  deriving Repr, DecidableEq

/-- A person on an educator's post in a preschool institution of Unsko-sanski kanton. -/
structure Educator where
  level : Level
  /-- The qualification is of a teaching branch ('nastavničkog smjera'). -/
  teachingBranch : Bool
  /-- The qualification is in preschool education ('u oblasti predškolskog odgoja', 'smjer odgajatelj'). -/
  preschoolBranch : Bool
  /-- She meets the general conditions of USK čl. 42 st. 1 (citizenship, age, health, no conviction, …). -/
  generalConditions : Bool
  /-- Years of service. -/
  serviceYears : Nat
  /-- She was employed in a preschool institution when the framework law entered into force (2007). -/
  inPostAtFrameworkEntry : Bool
  /-- A cantonal law gives her a period to obtain the required qualification. -/
  cantonalPeriodToQualify : Bool
  deriving Repr

/-- The two readings of framework čl. 54 st. 3. -/
inductive Reading where
  /-- The transition for staff in post when the framework law entered into force, as the cantonal law regulates it. -/
  | transitional
  /-- Any period a cantonal law gives an employee with an inappropriate qualification to qualify. -/
  | anyPeriod
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

def uskSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 5/26",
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

/-- Framework čl. 54 st. 1: 'Stupanjem na snagu ovog zakona, odgajatelji koji rade s djecom u odgojno-obrazovnom
procesu moraju imati visoku stručnu spremu u oblasti predškolskog odgoja.'

Conditions encoded: a person on an educator's post. Compliant: she does not work with the children, or she has a
higher (visoka) qualification in preschool education. Exceptions: st. 2, st. 3 on the reading `r`. -/
def frameworkQualification (r : Reading) : Norm Educator Bool :=
  { source := frameworkSource "čl. 54 st. 1"
    scope := fun _ => True
    exceptions := [longService, transition r]
    deontic := .duty fun e works => works = true → e.level = .visoka ∧ e.preschoolBranch = true }

/-- USK čl. 41 st. 2: 'Radno mjesto odgajatelja u predškolskoj ustanovi može imati osoba koja, uz opće uvjete propisane
ovim Zakonom, ima višu (VI) ili visoku školsku spremu (VII) nastavničkog smjera, …'.

Conditions encoded: the general conditions, and a VI or VII qualification of a teaching branch (the Bologna alternative,
'na nastavničkom fakultetu - smjer odgajatelj', is not needed for the witness and is left out, which only narrows the
cantonal norm). Allowed: employment on the post, working with the children. -/
def uskEducator : Norm Educator Bool :=
  { source := uskSource "čl. 41 st. 2"
    scope := fun e => e.generalConditions = true ∧ (e.level = .visa ∨ e.level = .visoka) ∧ e.teachingBranch = true
    deontic := .permission fun _ works => works = true }

/-- Witness: in 2026 a public kindergarten in Bihać employs, after a public competition, an educator who completed a
two-year pedagogical academy (VI), preschool-education branch, in 2004 and has worked twelve years in a private
kindergarten elsewhere; she meets the general conditions, was not employed in a preschool institution in 2007, and no
cantonal law gives her a period to obtain a further qualification. She leads a kindergarten group. -/
def witness : Educator :=
  { level := .visa, teachingBranch := true, preschoolBranch := true, generalConditions := true, serviceYears := 12,
    inPostAtFrameworkEntry := false, cantonalPeriodToQualify := false }

theorem framework_applies (r : Reading) : (frameworkQualification r).applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp only [frameworkQualification, List.mem_cons, List.mem_nil_iff, or_false] at he
  rcases he with rfl | rfl
  · simp [longService, witness]
  · cases r <;> simp [transition, witness]

theorem usk_applies : uskEducator.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, rfl⟩

/-- On either reading of framework st. 3, both norms govern the witness: the cantonal law allows a VI-level educator of a
teaching branch to hold the post and work with the children; the framework law requires an educator working with
children to have a higher (visoka) qualification in preschool education, and VI is not one. She has twelve years of
service, not more than twenty, and is given no period to qualify. Different legal orders and no deferring clause:
genuine. -/
theorem conflict_anyReading (r : Reading) : GenuineConflict (frameworkQualification r) uskEducator :=
  ⟨witness, ⟨framework_applies r, usk_applies, ⟨true, rfl, fun h => Level.noConfusion (h rfl).1⟩⟩,
    unsettled_of_order_ne (by cases r <;> decide) (fun h => h) (fun h => h)⟩

/-- The conflict on the reading of BIH-0347 (`.transitional`), the theorem `findings.json` names. -/
theorem conflict : GenuineConflict (frameworkQualification .transitional) uskEducator :=
  conflict_anyReading .transitional

/-- Control: a VII-level educator in preschool education meets both laws. -/
theorem no_collision_visoka (r : Reading) :
    ¬ Collide (frameworkQualification r) uskEducator { witness with level := .visoka } := by
  intro ⟨_, _, c, hc, h⟩
  exact h (fun _ => ⟨rfl, rfl⟩)

/-- Control: with more than twenty years of service the framework's st. 2 lets her stay. -/
theorem no_collision_longService (r : Reading) :
    ¬ Collide (frameworkQualification r) uskEducator { witness with serviceYears := 21 } :=
  not_collide_of_defeated_left ⟨longService, by simp [frameworkQualification], by decide, by decide⟩

end BihLaw.Findings.Bih0263
