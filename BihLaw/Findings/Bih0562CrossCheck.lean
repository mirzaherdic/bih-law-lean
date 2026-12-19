import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0562, cross-check (MH-608)

Second formalization, written without reading `BihLaw.Findings.Bih0562` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Cantonal law.** Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj (Narodne novine Županije
Posavske 8/08, 10/16, 11/22, 6/26):

* čl. 14: "U godini prije polaska u osnovnu školu predškolski odgoj (program "predškole") obavezan je i besplatan
  za svu djecu predškolskog uzrasta, a provodit će ga nastavnici predškolskog odgoja, ili posebno educirani
  nastavnici razredne nastave ukoliko se isti realizira pri osnovnoj školi."
* čl. 37 st. 2: "Program "predškole" izvodi se u predškolskim ustanovama, ili pri osnovnim školama, ovisno o
  kapacitetima predškolskih i školskih ustanova."

*Reading.* Where the predškola runs at a primary school, specially trained class teachers ("posebno educirani
nastavnici razredne nastave") may carry it out. 'Provodit će ga … ili …' names who carries out the programme; the
second alternative is read as a permission for the case it names. Its conditions: the predškola programme, run at
a primary school, carried out by a class teacher who is specially trained.

*Changed after the comparison (MH-608).* Written blind, 'posebno educirani' was a `Bool` the witness set to true.
The act does not say what training that is, so it is a condition only the body engaging the teacher can determine:
it is now an `OpenTerm` (as in the first module), and `conflict` takes its determination as a hypothesis.

**State law.** Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH
88/07):

* čl. 29 st. 2: "Različite programe predškolskog odgoja i obrazovanja u javnom i privatnom sektoru realiziraju
  odgajatelji, specijalizirani stručnjaci različitih profila (pedagozi, specijalni pedagozi, logopedi, psiholozi,
  ljekari, socijalni radnici) s visokom stručnom spremom."
* čl. 30: "U realizaciji programa odgojno-obrazovnog rada mogu učestvovati i lica s visokom, višom i srednjom
  stručnom spremom vaspitno-obrazovnog i medicinskog smjera u svojstvu asistenta i volontera."
* čl. 54 st. 1: "… odgajatelji koji rade s djecom u odgojno-obrazovnom procesu moraju imati visoku stručnu spremu
  u oblasti predškolskog odgoja."
* čl. 16 st. 1: "U godini pred polazak u osnovnu školu, predškolski odgoj i obrazovanje obavezno je za svu djecu
  predškolskog uzrasta." (the predškola is a programme of preschool education under the act; st. 2 leaves to the
  cantons financing, programmes and duration, not who carries them out)

*Reading.* Čl. 29 st. 2 is read as a closed list of who carries out ('realiziraju') programmes of preschool
education, public or private, wherever they run: educators (who under čl. 54 st. 1 have higher education in
preschool education) and the six named specialists, all with higher education. Persons of educational orientation
outside it take part only as assistants or volunteers (čl. 30). A class teacher (higher education in class
teaching) is neither an educator in that sense nor one of the six specialists, so carrying out the programme in
their own right is outside the list; 'posebno educirani' (special training) does not make the teacher an educator.
Encoded as a duty on who carries out the programme.

**Priority.** A cantonal and a state law: different legal orders; neither text yields to the other.

**Conduct.** Who carries out the predškola programme: its lead (not an assistant).
-/

namespace BihLaw.Findings.Bih0562CrossCheck

open BihLaw

/-- Profile of the person carrying out the programme. -/
inductive Profile where
  /-- an educator with higher education in preschool education (state čl. 54 st. 1; cantonal "nastavnik
  predškolskog odgoja") -/
  | preschoolEducator
  /-- one of the specialists of state čl. 29 st. 2 with higher education (pedagogue, special pedagogue, speech
  therapist, psychologist, physician, social worker) -/
  | listedSpecialist
  /-- a class teacher ("nastavnik razredne nastave") -/
  | classTeacher
  | other
  deriving Repr, DecidableEq

/-- The year-before-school preschool programme ("predškola") in Županija Posavska. -/
structure Situation where
  /-- the programme is run at a primary school (cantonal čl. 14, čl. 37 st. 2) -/
  atPrimarySchool : Bool
  deriving Repr, DecidableEq

structure Conduct where
  /-- who carries out the programme -/
  carriedOutBy : Profile
  deriving Repr, DecidableEq

def zakon (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 8/08, 10/16, 11/22, 6/26", article }

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07", article }

/-- Cantonal čl. 14: "posebno educirani nastavnici razredne nastave" (changed after the comparison: an open
term, not a `Bool`). -/
def specialTraining : OpenTerm Situation :=
  { term := "posebno educirani",
    source := zakon "čl. 14",
    decidedBy := "the primary school that engages the class teacher for the predškola, under the cantonal Ministry",
    why := "the law does not say what training makes a class teacher 'posebno educiran'" }

/-- Cantonal čl. 14: the predškola "provodit će ga nastavnici predškolskog odgoja, ili posebno educirani nastavnici
razredne nastave ukoliko se isti realizira pri osnovnoj školi". Conditions: the programme runs at a primary school
and the class teacher is specially trained (open term). Permission: a class teacher carries it out. -/
def cantonClassTeacher : Norm Situation Conduct :=
  { source := zakon "čl. 14",
    scope := fun s => s.atPrimarySchool = true ∧ specialTraining.Holds s,
    deontic := .permission fun _ c => c.carriedOutBy = .classTeacher }

/-- State čl. 29 st. 2 (with čl. 30, čl. 54 st. 1): programmes of preschool education "realiziraju odgajatelji,
specijalizirani stručnjaci različitih profila (…) s visokom stručnom spremom". Condition: a programme of preschool
education (every situation of the type: the predškola is one, čl. 16 st. 1). Duty: it is carried out by an educator
or a listed specialist. -/
def stateProfiles : Norm Situation Conduct :=
  { source := okvirni "čl. 29 st. 2",
    scope := fun _ => True,
    deontic := .duty fun _ c => c.carriedOutBy = .preschoolEducator ∨ c.carriedOutBy = .listedSpecialist }

/-- The predškola run at a primary school. -/
def witness : Situation := { atPrimarySchool := true }

theorem clash : Deontic.Clash cantonClassTeacher.deontic stateProfiles.deontic witness := by
  refine ⟨⟨.classTeacher⟩, rfl, ?_⟩
  intro h
  rcases h with h | h <;> exact absurd h (by decide)

theorem unsettled :
    ¬ Settled cantonClassTeacher stateProfiles ∧ ¬ Settled stateProfiles cantonClassTeacher :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: a primary school in Županija Posavska runs the compulsory year-before-school programme, and a
class teacher whom the school determines to be specially trained carries it out. Cantonal čl. 14 allows that; state čl. 29 st. 2
has preschool programmes carried out by educators (higher education in preschool education, čl. 54 st. 1) and the
listed specialists, others taking part only as assistants (čl. 30). Different legal orders, no yielding clause:
genuine. -/
theorem conflict (h : Determined [specialTraining] witness) :
    GenuineConflict cantonClassTeacher stateProfiles :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (List.mem_singleton.mpr rfl)⟩, Norm.applies_of_no_exceptions rfl trivial, clash⟩,
    unsettled⟩

/-- Control: at a preschool institution the cantonal permission for class teachers does not apply; no collision. -/
theorem no_collision_at_institution :
    ¬ Collide cantonClassTeacher stateProfiles { witness with atPrimarySchool := false } := by
  intro ⟨⟨⟨h, _⟩, _⟩, _⟩
  exact Bool.noConfusion (h : false = true)

end BihLaw.Findings.Bih0562CrossCheck
