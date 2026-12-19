import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0562: who may carry out the compulsory programme before school ('predškola') in Županija Posavska: preschool programmes are carried out by educators and the listed specialists with higher education, persons of educational orientation taking part only as assistants (state Okvirni zakon o predškolskom odgoju i obrazovanju čl. 29 st. 2, čl. 30) vs, where the programme runs at a primary school, specially trained class teachers may carry it out (Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj čl. 14)

Formalized in MH-602.

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 1 st. 1: it
sets 'principi, ciljevi, standardi i normativi za pripremu zajedničkih nastavnih jezgri programa za obavljanje funkcije
predškolskog odgoja i obrazovanja, kao i upravljanje, rukovođenje, stručni standardi, … i druga pitanja u vezi s
organizacijom i osnivanjem predškolskih ustanova'. čl. 16 st. 1: 'U godini pred polazak u osnovnu školu, predškolski
odgoj i obrazovanje obavezno je za svu djecu predškolskog uzrasta.' čl. 18 st. 1: 'Predškolski odgoj i obrazovanje
realiziraju se u javnim i privatnim predškolskim ustanovama.' čl. 29 st. 2 (DIO ČETVRTI - STRUČNI STANDARDI,
POGLAVLJE I. PROFILI ZA OBAVLJANJE FUNKCIJE ODGAJATELJA): 'Različite programe predškolskog odgoja i obrazovanja u javnom
i privatnom sektoru realiziraju odgajatelji, specijalizirani stručnjaci različitih profila (pedagozi, specijalni
pedagozi, logopedi, psiholozi, ljekari, socijalni radnici) s visokom stručnom spremom.' čl. 30: 'U realizaciji
programa odgojno-obrazovnog rada mogu učestvovati i lica s visokom, višom i srednjom stručnom spremom
vaspitno-obrazovnog i medicinskog smjera u svojstvu asistenta i volontera.' čl. 54 st. 2–3 (transition). čl. 1 st. 2:
its standards 'ne mogu se smanjivati'; čl. 3 binds the cantons' education authorities; čl. 51 (harmonisation).

Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj (Narodne novine Županije Posavske 8/08, 10/16, 11/22,
6/26; čl. 14 and čl. 37 st. 2 are original text), čl. 14: 'U godini prije polaska u osnovnu školu predškolski odgoj
(program "predškole") obavezan je i besplatan za svu djecu predškolskog uzrasta, a provodit će ga nastavnici
predškolskog odgoja, ili posebno educirani nastavnici razredne nastave ukoliko se isti realizira pri osnovnoj školi.'
čl. 37 st. 2: 'Program "predškole" izvodi se u predškolskim ustanovama, ili pri osnovnim školama, ovisno o kapacitetima
predškolskih i školskih ustanova.' čl. 77 st. 1: the canton's budget funds the programme 'ukoliko se isti odvija u
osnovnoj školi'.

Modelling choices.
* Situation: a person engaged to carry out the 'predškola' programme in the canton: where it runs (`Venue`), whether he
  is an educator or one of the specialists framework čl. 29 st. 2 lists, whether he has higher education, the facts of
  framework čl. 54 st. 2–3, whether he is a class teacher.
* Conduct: whether the person carries out the programme himself (`Bool`), rather than taking part as an assistant or
  volunteer beside someone who does (framework čl. 30).
* ŽP čl. 14 is read as a permission for its second group: 'provodit će ga … ili posebno educirani nastavnici razredne
  nastave ukoliko se isti realizira pri osnovnoj školi'. 'posebno educirani' is not defined anywhere in the act: an
  `OpenTerm`, decided by whoever engages the teacher; the conflict holds if the teacher is determined to be specially
  trained (`Determined [specialTraining] witness`). The term only narrows the permission; it does not make a class
  teacher an educator.
* The framework norm, the reading BIH-0346 and BIH-0541 were certified on: čl. 29 st. 2 with čl. 30 states who carries
  out preschool programmes: educators and the listed specialists with higher education; others with higher education
  'vaspitno-obrazovnog … smjera', a class teacher's case, take part only as assistants or volunteers. A class teacher
  is neither an 'odgajatelj' nor a listed specialist.
* **The framework's reach decides it** (`Reach`). The ŽP permission governs only a programme run at a primary school,
  which BIH-0346 and BIH-0541 did not have to decide. `.everyProgramme` (the reading taken): čl. 29 st. 2 speaks of
  'Različite programe predškolskog odgoja i obrazovanja u javnom i privatnom sektoru', not of programmes in preschool
  institutions; the compulsory year is 'predškolski odgoj i obrazovanje' (framework čl. 16 st. 1, and ŽP čl. 14 itself
  calls the 'predškola' 'predškolski odgoj'); čl. 1 st. 1 sets standards 'za obavljanje funkcije predškolskog odgoja i
  obrazovanja' as well as the matters of preschool institutions; a public primary school is in the public sector.
  `.institutionsOnly`: the framework's professional standards bind only preschool institutions (čl. 18 st. 1, čl. 23
  'U predškolskim ustanovama … koriste se sljedeći programi'); then it does not govern a programme at a school and
  nothing collides (`no_collision_institutionsOnly`). On that reading the cantonal arrangement still sits against
  čl. 18 st. 1 (preschool education is realised in preschool institutions), which is another question, not formalized.
* Framework čl. 54 st. 2 and st. 3 are `Exception`s; st. 3 on the transitional reading of BIH-0347 and BIH-0541.
* Binding force: framework čl. 3, čl. 51, čl. 1 st. 2. No provision in corpus ranks the framework law above cantonal
  law; whether the State could bind the cantons in preschool education is a constitutional question this module does
  not decide. No clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0562

/-- Where the 'predškola' programme runs (ŽP čl. 37 st. 2). -/
inductive Venue where
  | preschoolInstitution
  | primarySchool
  deriving Repr, DecidableEq

/-- A person engaged to carry out the 'predškola' programme in Županija Posavska. -/
structure Person where
  venue : Venue
  /-- He is an educator, or a pedagogue, special pedagogue, speech therapist, psychologist, doctor or social worker. -/
  educatorOrListedSpecialist : Bool
  /-- He has higher education ('visoka stručna sprema'). -/
  higherEducation : Bool
  /-- An educator with more than 20 years' service (framework čl. 54 st. 2). -/
  over20YearsEducator : Bool
  /-- Employed with an unsuitable qualification when the framework law entered into force (čl. 54 st. 3). -/
  inPostAtEntry : Bool
  /-- He is a class teacher ('nastavnik razredne nastave'). -/
  classTeacher : Bool
  deriving Repr

/-- Two readings of the reach of framework čl. 29 st. 2. -/
inductive Reach where
  /-- Every preschool programme in the public or private sector, wherever it runs. -/
  | everyProgramme
  /-- Only programmes run in preschool institutions. -/
  | institutionsOnly
  deriving Repr, DecidableEq

/-- Whether a reading of čl. 29 st. 2 covers a programme at a venue. -/
def Reach.covers : Reach → Venue → Bool
  | .everyProgramme, _ => true
  | .institutionsOnly, v => v == .preschoolInstitution

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 8/08, 10/16, 11/22, 6/26",
    article := article }

/-- ŽP čl. 14: 'posebno educirani nastavnici razredne nastave'. -/
def specialTraining : OpenTerm Person :=
  { term := "posebno educirani"
    source := cantonSource "čl. 14"
    decidedBy := "the primary school that engages the class teacher for the 'predškola' programme, under the Ministry, which adopts the programme (čl. 77 st. 3)"
    why := "the law does not say what training makes a class teacher 'posebno educiran'" }

/-- Framework čl. 54 st. 2 (written for every educator with more than 20 years' service, which only narrows the
norm). -/
def longService : Exception Person :=
  { source := frameworkSource "čl. 54 st. 2"
    holds := fun p => p.over20YearsEducator = true }

/-- Framework čl. 54 st. 3, on the transitional reading (as BIH-0347, BIH-0541). -/
def transition : Exception Person :=
  { source := frameworkSource "čl. 54 st. 3"
    holds := fun p => p.inPostAtEntry = true }

/-- Framework čl. 29 st. 2 with čl. 30: 'Različite programe predškolskog odgoja i obrazovanja u javnom i privatnom
sektoru realiziraju odgajatelji, specijalizirani stručnjaci različitih profila (…) s visokom stručnom spremom.'; 'lica
s visokom, višom i srednjom stručnom spremom vaspitno-obrazovnog i medicinskog smjera' 'mogu učestvovati … u svojstvu
asistenta i volontera'.

Conditions encoded: a preschool programme the reading `r` covers. Exceptions: čl. 54 st. 2, st. 3. Compliant: the
person carries out the programme only if he is an educator or a listed specialist with higher education. -/
def frameworkWho (r : Reach) : Norm Person Bool :=
  { source := frameworkSource "čl. 29 st. 2"
    scope := fun p => r.covers p.venue = true
    exceptions := [longService, transition]
    deontic := .duty fun p carries =>
      carries = true → p.educatorOrListedSpecialist = true ∧ p.higherEducation = true }

/-- ŽP čl. 14: '… a provodit će ga nastavnici predškolskog odgoja, ili posebno educirani nastavnici razredne nastave
ukoliko se isti realizira pri osnovnoj školi.'

Conditions encoded: the programme runs at a primary school; the person is a class teacher; he is specially trained
(open term). Allowed: he carries out the programme. -/
def cantonClassTeacher : Norm Person Bool :=
  ({ source := cantonSource "čl. 14"
     applies := fun p => p.venue = .primarySchool ∧ p.classTeacher = true ∧ specialTraining.Holds p
     allows := fun _ carries => carries = true } : Permission Person Bool).toNorm

/-- Witness: in 2026 a primary school in Odžak runs the 'predškola' programme (ŽP čl. 37 st. 2). A class teacher (VII/1,
class teaching), who completed a course for the programme and was never employed in a preschool institution, leads
the group alone. -/
def witness : Person :=
  { venue := .primarySchool, educatorOrListedSpecialist := false, higherEducation := true,
    over20YearsEducator := false, inPostAtEntry := false, classTeacher := true }

theorem framework_applies : (frameworkWho .everyProgramme).applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [frameworkWho, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> simp [longService, transition, witness]

/-- If the class teacher is determined to be specially trained, both norms govern on the reading that framework čl. 29
st. 2 reaches every preschool programme: the cantonal law allows her to carry out the programme, the framework law
lets her, neither an educator nor a listed specialist, only assist (čl. 30). Different legal orders and no deferring
clause: genuine. -/
theorem conflict (h : Determined [specialTraining] witness) :
    GenuineConflict (frameworkWho .everyProgramme) cantonClassTeacher :=
  ⟨witness, ⟨framework_applies,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h _ (List.mem_singleton.mpr rfl)⟩,
    ⟨true, rfl, fun hc => Bool.noConfusion (hc rfl).1⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the reading that the framework's standards bind only programmes in preschool institutions, the cantonal
permission, which governs only at a primary school, never meets the framework norm. -/
theorem no_collision_institutionsOnly (p : Person) :
    ¬ Collide (frameworkWho .institutionsOnly) cantonClassTeacher p := by
  intro ⟨⟨hs, _⟩, ⟨⟨hv, _⟩, _⟩, _⟩
  simp [frameworkWho, Reach.covers, hv] at hs

/-- Control: if a class teacher counted as one of the framework's specialists (the parenthesis read as examples), her
higher education would satisfy čl. 29 st. 2 and nothing collides. -/
theorem no_collision_if_listed :
    ¬ Collide (frameworkWho .everyProgramme) cantonClassTeacher
      { witness with educatorOrListedSpecialist := true } := by
  intro ⟨_, _, c, _, hn⟩
  exact hn fun _ => ⟨rfl, rfl⟩

end BihLaw.Findings.Bih0562
