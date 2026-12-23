import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0980: educators in preschool institutions of Zeničko-dobojski kanton: a VI-level (viša) qualification in preschool education suffices (ZDK Zakon o predškolskom odgoju i obrazovanju čl. 42 st. 2) vs educators working with children must have higher (visoka) education in preschool education (state Okvirni zakon o predškolskom odgoju i obrazovanju čl. 54 st. 1)

Formalized in MH-904, the shape of the certified BIH-0263 (Unsko-sanski kanton).

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 54 st. 1:
'Stupanjem na snagu ovog zakona, odgajatelji koji rade s djecom u odgojno-obrazovnom procesu moraju imati visoku stručnu
spremu u oblasti predškolskog odgoja.' st. 2: 'Odgajatelji koji imaju više od 20 godina staža sa višom i srednjom
školskom spremom mogu ostati u odgojno-obrazovnom procesu do odlaska u penziju.' st. 3: 'Prijelazni period za zaposlene s
neodgovarajućom stručnom spremom regulira se zakonom koji utvrde nadležne obrazovne vlasti.' čl. 3 binds the cantons'
education authorities and the registered institutions; čl. 51: cantonal laws to be aligned within six months; čl. 53
st. 2: private institutions too.

Zakon o predškolskom odgoju i obrazovanju (Službene novine Zeničko-dobojskog kantona 12/26), čl. 42 st. 2: 'Odgajatelji
koji rade u predškolskoj ustanovi trebaju imati najmanje VI stepen stručne spreme iz oblasti predškolskog odgoja i
obrazovanja ili završeno visoko obrazovanje najmanje prvog ciklusa Bolonjskog sistema studiranja s najmanje 180 ECTS
bodova.' st. 1: educational staff need the qualification 'i utvrđenu zdravstvenu sposobnost'. čl. 52 st. 4: 'Izuzetno,
zbog osiguranja stručne zastupljenosti, odnosno nesmetanog odvijanja odgojno-obrazovnog procesa, a do okončanja postupka
po raspisanom javnom oglasu direktor predškolske ustanove može, bez javnog oglasa, primiti u radni odnos na određeno
vrijeme osobu koja ispunjava uvjete utvrđene zakonom, u periodu do najviše tri mjeseca.' čl. 53 st. 1: only if no
'osoba koja ispunjava uvjete iz člana 42. stav (2) ovog Zakona' applies may a 'nestručna osoba' be taken on.

Modelling choices.
* **Minimum or permission.** Unlike the USK text ('može imati osoba koja …'), čl. 42 st. 2 is worded as a minimum
  ('trebaju imati najmanje'). Read as a bare duty it would not collide with the framework: an educator with a visoka
  qualification meets both (`no_collision_if_only_minimum`). It is read as also allowing the post to whoever meets it,
  because the act treats it so: čl. 53 st. 1 calls such an applicant the one who 'ispunjava uvjete' and only without one
  opens the post to a 'nestručna osoba'; čl. 41 st. 1 gives educational work to educators; čl. 42 st. 3–4 word the sister
  rules as 'mogu obavljati lica sa … najmanje'; and čl. 52 st. 4 says in terms that the director 'može … primiti' a person
  who meets the conditions of the law. `conflict` rests on čl. 42 st. 2 so read; `conflict_shortTerm` rests on the express
  permission of čl. 52 st. 4 instead.
* Situation: a person on an educator's post in a preschool institution of the canton, with her qualification, health
  fitness, years of service and the facts of framework st. 3 and of čl. 52 st. 4.
* Conduct: whether she is employed on the post and works with the children (`Bool`).
* 'Visoka stručna sprema' in framework čl. 54 st. 1 excludes 'viša' (VI): st. 2 lets only educators with more than 20
  years 'sa višom i srednjom školskom spremom' stay, which would say nothing if VI met st. 1.
* The Bologna alternative of čl. 42 st. 2 names no field; it is encoded as written, and nothing rests on it.
* Framework st. 2 and st. 3 are `Exception`s, st. 3 on the two readings of BIH-0263. The witness falls under neither: she
  was not employed in 2007, and no cantonal provision gives her a period to qualify (ZDK čl. 84 keeps only staff with more
  than 20 years of service in a preschool institution).
* The Standardi i normativi čl. 42 st. 1 and 5 refer to are not in corpus; the witness is taken to meet them.
* Binding force: framework čl. 3, čl. 51. No provision in corpus ranks the framework law above cantonal law; whether the
  State could bind the cantons in preschool education is a constitutional question this module does not decide. No clause
  of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0980

/-- The level of a qualification. -/
inductive Level where
  /-- VI, 'viša stručna / školska sprema'. -/
  | visa
  /-- VII, 'visoka stručna sprema', or a completed Bologna cycle. -/
  | visoka
  /-- Secondary or none. -/
  | other
  deriving Repr, DecidableEq

/-- A person on an educator's post in a preschool institution of Zeničko-dobojski kanton. -/
structure Educator where
  level : Level
  /-- The qualification is in preschool education ('iz oblasti predškolskog odgoja i obrazovanja'). -/
  preschoolBranch : Bool
  /-- At least a first Bologna cycle with at least 180 ECTS, of any field. -/
  bologna180 : Bool
  /-- Established fitness for the work (ZDK čl. 42 st. 1). -/
  healthFit : Bool
  /-- Years of service. -/
  serviceYears : Nat
  /-- She was employed in a preschool institution when the framework law entered into force (2007). -/
  inPostAtFrameworkEntry : Bool
  /-- A cantonal law gives her a period to obtain the required qualification. -/
  cantonalPeriodToQualify : Bool
  /-- A public competition for the post is announced and not yet concluded (ZDK čl. 52 st. 4). -/
  competitionPending : Bool
  /-- Employing her secures professional staffing or the undisturbed educational process (ZDK čl. 52 st. 4). -/
  neededForProcess : Bool
  /-- The fixed-term employment is within the three months of ZDK čl. 52 st. 4. -/
  withinThreeMonths : Bool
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

def zdkSource (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službene novine Zeničko-dobojskog kantona 12/26",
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

/-- The conditions of ZDK čl. 42 st. 1–2: 'trebaju imati najmanje VI stepen stručne spreme iz oblasti predškolskog odgoja
i obrazovanja ili završeno visoko obrazovanje najmanje prvog ciklusa Bolonjskog sistema studiranja s najmanje 180 ECTS
bodova', and 'utvrđenu zdravstvenu sposobnost'. -/
def Educator.meetsArticle42 (e : Educator) : Prop :=
  ((e.level = .visa ∨ e.level = .visoka) ∧ e.preschoolBranch = true ∨ e.bologna180 = true) ∧ e.healthFit = true

/-- ZDK čl. 42 st. 2, read with čl. 41 st. 1 and čl. 53 st. 1 ('osoba koja ispunjava uvjete iz člana 42. stav (2)'): who
meets the conditions may hold the educator's post and work with the children. -/
def zdkEducator : Norm Educator Bool :=
  { source := zdkSource "čl. 42 st. 2"
    scope := Educator.meetsArticle42
    deontic := .permission fun _ works => works = true }

/-- ZDK čl. 52 st. 4: 'direktor predškolske ustanove može, bez javnog oglasa, primiti u radni odnos na određeno vrijeme
osobu koja ispunjava uvjete utvrđene zakonom, u periodu do najviše tri mjeseca', 'zbog osiguranja stručne zastupljenosti,
odnosno nesmetanog odvijanja odgojno-obrazovnog procesa, a do okončanja postupka po raspisanom javnom oglasu'. The
conditions the law sets for an educator are those of čl. 42 st. 1–2. -/
def zdkShortTerm : Norm Educator Bool :=
  { source := zdkSource "čl. 52 st. 4"
    scope := fun e => e.meetsArticle42 ∧ e.competitionPending = true ∧ e.neededForProcess = true ∧
      e.withinThreeMonths = true
    deontic := .permission fun _ works => works = true }

/-- ZDK čl. 42 st. 2 read only as a minimum: whoever works as educator must meet its conditions, and nothing is said of
whether that is enough. -/
def zdkMinimum : Norm Educator Bool :=
  { source := zdkSource "čl. 42 st. 2"
    scope := fun _ => True
    deontic := .duty fun e works => works = true → e.meetsArticle42 }

/-- Witness: in September 2026 a kindergarten in Zenica, with a public competition for an educator under way, employs a
fit educator who completed a two-year pedagogical academy (VI), preschool-education branch, and has five years of
service; she was not employed in a preschool institution in 2007, and no cantonal law gives her a period to obtain a
further qualification. She works with a kindergarten group. -/
def witness : Educator :=
  { level := .visa, preschoolBranch := true, bologna180 := false, healthFit := true, serviceYears := 5,
    inPostAtFrameworkEntry := false, cantonalPeriodToQualify := false, competitionPending := true,
    neededForProcess := true, withinThreeMonths := true }

theorem framework_applies (r : Reading) : (frameworkQualification r).applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp only [frameworkQualification, List.mem_cons, List.mem_nil_iff, or_false] at he
  rcases he with rfl | rfl
  · simp [longService, witness]
  · cases r <;> simp [transition, witness]

theorem witness_meetsArticle42 : witness.meetsArticle42 :=
  ⟨Or.inl ⟨Or.inl rfl, rfl⟩, rfl⟩

/-- On either reading of framework st. 3, both norms govern the witness: the cantonal law accepts a VI-level educator in
preschool education; the framework law requires an educator working with children to have a higher (visoka)
qualification, and VI is not one. Five years of service, not more than twenty; no period to qualify. Different legal
orders and no deferring clause: genuine. -/
theorem conflict_anyReading (r : Reading) : GenuineConflict (frameworkQualification r) zdkEducator :=
  ⟨witness, ⟨framework_applies r, Norm.applies_of_no_exceptions rfl witness_meetsArticle42,
      ⟨true, rfl, fun h => Level.noConfusion (h rfl).1⟩⟩,
    unsettled_of_order_ne (by cases r <;> decide) (fun h => h) (fun h => h)⟩

/-- The conflict on the reading of BIH-0263 and BIH-0347 (`.transitional`), the theorem the finding names. -/
theorem conflict : GenuineConflict (frameworkQualification .transitional) zdkEducator :=
  conflict_anyReading .transitional

/-- The same witness under the express permission of ZDK čl. 52 st. 4: this conflict does not depend on reading čl. 42
st. 2 itself as a permission. -/
theorem conflict_shortTerm (r : Reading) : GenuineConflict (frameworkQualification r) zdkShortTerm :=
  ⟨witness, ⟨framework_applies r,
      Norm.applies_of_no_exceptions rfl ⟨witness_meetsArticle42, rfl, rfl, rfl⟩,
      ⟨true, rfl, fun h => Level.noConfusion (h rfl).1⟩⟩,
    unsettled_of_order_ne (by cases r <;> decide) (fun h => h) (fun h => h)⟩

/-- Control: read only as minimums, the two provisions never collide (not employing her honours both, and so does an
educator with the higher qualification). The finding rests on the cantonal law allowing whoever meets its minimum. -/
theorem no_collision_if_only_minimum (r : Reading) (e : Educator) :
    ¬ Collide (frameworkQualification r) zdkMinimum e := by
  intro ⟨_, _, h⟩
  exact h false ⟨fun hc => Bool.noConfusion hc, fun hc => Bool.noConfusion hc⟩

/-- Control: a VII-level educator in preschool education meets both laws. -/
theorem no_collision_visoka (r : Reading) :
    ¬ Collide (frameworkQualification r) zdkEducator { witness with level := .visoka } := by
  intro ⟨_, _, c, hc, h⟩
  exact h (fun _ => ⟨rfl, rfl⟩)

/-- Control: with more than twenty years of service the framework's st. 2 lets her stay. -/
theorem no_collision_longService (r : Reading) :
    ¬ Collide (frameworkQualification r) zdkEducator { witness with serviceYears := 21 } :=
  not_collide_of_defeated_left ⟨longService, by simp [frameworkQualification], by decide, by decide⟩

end BihLaw.Findings.Bih0980
