import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1241: who carries out the compulsory programme before school ('predškola') in Kanton 10: at a primary school also specially educated class teachers (Zakon o predškolskom odgoju i obrazovanju u Hercegbosanskoj županiji čl. 9) vs educators and the listed specialists with higher education, others only as assistants (state Okvirni zakon o predškolskom odgoju i obrazovanju čl. 29 st. 2, čl. 30)

Formalized in MH-963, in the shape of the certified BIH-0562 (the same words in Županija Posavska).

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07):
* čl. 29 st. 2: 'Različite programe predškolskog odgoja i obrazovanja u javnom i privatnom sektoru realiziraju odgajatelji,
  specijalizirani stručnjaci različitih profila (pedagozi, specijalni pedagozi, logopedi, psiholozi, ljekari, socijalni
  radnici) s visokom stručnom spremom.'
* čl. 30: 'U realizaciji programa odgojno-obrazovnog rada mogu učestvovati i lica s visokom, višom i srednjom stručnom
  spremom vaspitno-obrazovnog i medicinskog smjera u svojstvu asistenta i volontera.'
* čl. 16 st. 1: 'U godini pred polazak u osnovnu školu, predškolski odgoj i obrazovanje obavezno je za svu djecu …'.
* čl. 54 st. 2: educators with more than 20 years' service may stay until retirement; st. 3: 'Prijelazni period za zaposlene
  s neodgovarajućom stručnom spremom regulira se zakonom koji utvrde nadležne obrazovne vlasti.'

Zakon o predškolskom odgoju i obrazovanju u Hercegbosanskoj županiji (Narodne novine Hercegbosanske županije 8/09; paragraphs
counted by position):
* čl. 9: 'U godini prije polaska u osnovnu školu predškolski odgoj (program "predškole") obavezan je za svu djecu
  predškolskog uzrasta, a provodit će ga nastavnici predškolskog odgoja, ili posebno educirani nastavnici razredne nastave
  ukoliko se isti realizira pri osnovnoj školi.'
* čl. 29 st. 2: 'Program "predškole" izvodi se u predškolskim ustanovama, ili pri osnovnim školama …'.

Modelling choices.
* Situation: a person engaged for the 'predškola' in the canton. Conduct: whether the person carries the programme out (`true`)
  rather than only assisting someone who does.
* čl. 9 is read as a permission for its second group. 'posebno educirani' is defined nowhere in the act: an `OpenTerm`.
* The framework norm is read as in BIH-0346, BIH-0541 and BIH-0562: a closed list of who carries the programmes out, since
  čl. 30 would otherwise be idle. A class teacher is neither an 'odgajatelj' nor a listed specialist.
* **The framework's reach** (`Reach`) decides the finding, because the cantonal permission governs only at a primary school.
  Taken: every preschool programme. čl. 29 st. 2 speaks of programmes 'u javnom i privatnom sektoru', not of programmes in
  preschool institutions as čl. 23 and čl. 24 st. 1 do; the year before school is 'predškolski odgoj i obrazovanje' (čl. 16
  st. 1; canton čl. 9: 'predškolski odgoj'). Not taken: only programmes in preschool institutions
  (`no_collision_institutionsOnly`).
* čl. 24 st. 2 has the programmes themselves state the profiles of the staff who carry them out. It speaks of the programmes of
  st. 1, 'u predškolskim ustanovama', and a programme chooses among the profiles čl. 29 allows: no exception.
* čl. 16 st. 2 leaves financing, programmes and duration of the compulsory year to the cantons, not the staff.
* čl. 54 st. 2 and st. 3 are `Exception`s; st. 3 is read as transitional, for staff in post when the framework law came into
  force (BIH-0347, BIH-0541). The canton's own transitional rule (čl. 77 st. 2–3) concerns educators only.
* Two legal orders, no clause of either yields (`unsettled_of_order_ne`). Whether the State could bind the cantons in
  preschool education is a constitutional question this module does not decide.
-/

namespace BihLaw.Findings.Bih1241

/-- Where the 'predškola' runs (canton čl. 29 st. 2). -/
inductive Venue where
  | preschoolInstitution
  | primarySchool
  deriving Repr, DecidableEq

/-- A person engaged for the 'predškola' in Kanton 10. -/
structure Person where
  venue : Venue
  /-- An educator, or a pedagogue, special pedagogue, speech therapist, psychologist, doctor or social worker. -/
  educatorOrListedSpecialist : Bool
  /-- 'visoka stručna sprema' -/
  higherEducation : Bool
  /-- An educator with more than 20 years' service (framework čl. 54 st. 2). -/
  over20YearsEducator : Bool
  /-- Employed with an unsuitable qualification when the framework law came into force (čl. 54 st. 3). -/
  inPostAtEntry : Bool
  /-- 'nastavnik razredne nastave' -/
  classTeacher : Bool
  deriving Repr

/-- Two readings of the reach of framework čl. 29 st. 2. -/
inductive Reach where
  | everyProgramme
  | institutionsOnly
  deriving Repr, DecidableEq

def Reach.covers : Reach → Venue → Bool
  | .everyProgramme, _ => true
  | .institutionsOnly, v => v == .preschoolInstitution

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju u Hercegbosanskoj županiji",
    gazette := "Narodne novine Hercegbosanske županije 8/09",
    article := article }

/-- Canton čl. 9: 'posebno educirani nastavnici razredne nastave'. -/
def specialTraining : OpenTerm Person :=
  { term := "posebno educirani"
    source := cantonSource "čl. 9"
    decidedBy := "the primary school that engages the class teacher, under the supervision of the Ministry (čl. 68 st. 1)"
    why := "the law does not say what training makes a class teacher 'posebno educiran'" }

/-- Framework čl. 54 st. 2 (written for every educator with more than 20 years' service, which only narrows the norm). -/
def longService : Exception Person :=
  { source := frameworkSource "čl. 54 st. 2"
    holds := fun p => p.over20YearsEducator = true }

/-- Framework čl. 54 st. 3, on the transitional reading. -/
def transition : Exception Person :=
  { source := frameworkSource "čl. 54 st. 3"
    holds := fun p => p.inPostAtEntry = true }

/-- Framework čl. 29 st. 2 with čl. 30 (quoted above).

Conditions encoded: a preschool programme that the reading `r` covers. Exceptions: čl. 54 st. 2 and st. 3. Compliant: the
person carries the programme out only as an educator or a listed specialist with higher education. -/
def frameworkWho (r : Reach) : Norm Person Bool :=
  { source := frameworkSource "čl. 29 st. 2"
    scope := fun p => r.covers p.venue = true
    exceptions := [longService, transition]
    deontic := .duty fun p carries =>
      carries = true → p.educatorOrListedSpecialist = true ∧ p.higherEducation = true }

/-- Canton čl. 9 (quoted above).

Conditions encoded: the programme runs at a primary school; the person is a class teacher; the teacher is specially educated
(open term). Allowed: carrying the programme out. -/
def cantonClassTeacher : Norm Person Bool :=
  ({ source := cantonSource "čl. 9"
     applies := fun p => p.venue = .primarySchool ∧ p.classTeacher = true ∧ specialTraining.Holds p
     allows := fun _ carries => carries = true } : Permission Person Bool).toNorm

/-- Witness: in 2026 a primary school in Glamoč runs the 'predškola'. A class teacher with higher education who completed a
course for the programme, and never worked in a preschool institution, leads the group alone. -/
def witness : Person :=
  { venue := .primarySchool, educatorOrListedSpecialist := false, higherEducation := true,
    over20YearsEducator := false, inPostAtEntry := false, classTeacher := true }

theorem framework_applies : (frameworkWho .everyProgramme).applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [frameworkWho, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> simp [longService, transition, witness]

/-- If the class teacher is determined to be specially educated, both norms govern: the cantonal law allows the teacher to
carry the programme out, the framework law, on the reading that it reaches every preschool programme, only to assist. -/
theorem conflict (h : Determined [specialTraining] witness) :
    GenuineConflict (frameworkWho .everyProgramme) cantonClassTeacher :=
  ⟨witness, ⟨framework_applies,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h _ (List.mem_singleton.mpr rfl)⟩,
    ⟨true, rfl, fun hc => Bool.noConfusion (hc rfl).1⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The reading not taken: if the framework's standard binds only programmes in preschool institutions, the two norms never
meet. -/
theorem no_collision_institutionsOnly (p : Person) :
    ¬ Collide (frameworkWho .institutionsOnly) cantonClassTeacher p := by
  intro ⟨⟨hs, _⟩, ⟨⟨hv, _⟩, _⟩, _⟩
  simp [frameworkWho, Reach.covers, hv] at hs

/-- Control: if a class teacher counted as a listed specialist (the parenthesis read as examples), nothing collides. -/
theorem no_collision_if_listed :
    ¬ Collide (frameworkWho .everyProgramme) cantonClassTeacher
      { witness with educatorOrListedSpecialist := true } := by
  intro ⟨_, _, c, _, hn⟩
  exact hn fun _ => ⟨rfl, rfl⟩

end BihLaw.Findings.Bih1241
