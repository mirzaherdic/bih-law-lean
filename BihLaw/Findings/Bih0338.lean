import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0338 (rejected): budget-financed student who enrols the next year with carried-over courses: tuition 'ako ne ispuni uslove za upis naredne godine studija' (RS Zakon o visokom obrazovanju čl. 123 st. 1 tač. 1) vs budget financing of every year enrolled for the first time (čl. 123 st. 5), with the carry-over enrolment of čl. 75 st. 2 (107/24)

Zakon o visokom obrazovanju (Republika Srpska; Službeni glasnik Republike Srpske 67/20, 107/24; 107/24 applied by hand
in `corpus/`, not an official consolidated text; 107/24 čl. 18 replaced the whole of čl. 75 and čl. 28 edited the
references of čl. 123 st. 1, 5 and 6). Examined in MH-498.

čl. 123 st. 1 tač. 1: tuition is the amount 'kojim redovni student prvog i drugog ciklusa studija koji je upisan u
skladu sa članom 69. stav 3. ovog zakona učestvuje u sufinansiranju ukupnih troškova za jednu godinu studija, ako ne
ispuni uslove za upis naredne godine studija, odnosno ako obnavlja godinu'.
čl. 123 st. 5: 'Redovni studenti prvog i drugog ciklusa studija koji su upisani u skladu sa članom 69. stav 3. ovog
zakona finansiraju se iz budžeta Republike u prvoj i svakoj narednoj godini studija koju prvi put upisuju.'
čl. 75 st. 1: 'Student stiče uslove za upis naredne godine studija ako je u studijskoj godini u koju je upisan ostvario
najmanje 45 ECTS bodova.' St. 2: 'Student koji nije ostvario uslove za upis naredne godine studija iz stava 1. ovog
člana, ima pravo upisa naredne godine sa pravom prenosa 15 ECTS bodova, …' St. 3: 'U slučaju da student ne ispuni
uslove za upis naredne godine studija, obnavlja godinu i ima pravo da prati nastavu i polaže ispite iz naredne godine
studija do broja ECTS bodova koje je ostvario u prethodnoj godini studija.'
čl. 51 st. 1 tač. 7: the board 'predlaže Ministarstvu visinu školarine za redovne studente prvog i drugog ciklusa
studija koji obnavljaju godinu u kojoj su bili finansirani iz budžeta Republike'; tač. 9: enrolment fee for budget
students 'odnosno studente koji obnavljaju godinu u kojoj su bili finansirani iz budžeta Republike'.

The two readings of 'ako ne ispuni uslove za upis naredne godine studija' in čl. 123 st. 1 tač. 1:
* `literal`: has not met the condition of čl. 75 st. 1 (45 ECTS). Then a student who enrols the next year under
  st. 2 both pays tuition and is budget-financed: the candidate's collision (`collide_literal`).
* `act`: cannot enrol the next year, so repeats it. čl. 75 as written by 107/24 uses the bare words in st. 3 for the
  repeater ('ne ispuni uslove za upis naredne godine studija, obnavlja godinu') and the qualified ones in st. 2 for the
  carry-over student ('uslove … iz stava 1.'); read otherwise, st. 2 and st. 3 of the one article would give the same
  student the right to enrol the next year and the duty to repeat. Tač. 1 repeats st. 3's words with 'odnosno ako
  obnavlja godinu', and čl. 51 st. 1 tač. 7 and 9 name the tuition of budget students as that of students 'koji
  obnavljaju godinu'. On this reading the two norms never govern the same student (`compatible`).
-/

namespace BihLaw.Findings.Bih0338

/-- How a student goes on after a year of study (čl. 75). -/
inductive Route where
  /-- Met the condition of st. 1 (at least 45 ECTS) and enrols the next year. -/
  | progresses
  /-- Did not meet st. 1, enrols the next year carrying at most 15 ECTS or two courses (st. 2). -/
  | carriesOver
  /-- Cannot enrol the next year and repeats the year (st. 3). -/
  | repeats
  deriving DecidableEq, Repr

/-- A full-time first- or second-cycle student at a public institution, at the enrolment for a new academic year. -/
structure Student where
  /-- Enrolled within the number the Vlada fixed (čl. 69 st. 3). -/
  budgetQuota : Bool
  route : Route
  deriving Repr

/-- Who pays for the year. -/
structure Payment where
  /-- The student co-finances the year by tuition. -/
  paysTuition : Bool
  deriving DecidableEq, Repr

/-- The readings of 'ako ne ispuni uslove za upis naredne godine studija'. -/
inductive Reading where
  /-- Has not met the condition of čl. 75 st. 1. -/
  | literal
  /-- Cannot enrol the next year (neither st. 1 nor st. 2), as in čl. 75 st. 3: repeats. -/
  | act
  deriving DecidableEq, Repr

/-- The students tač. 1 makes co-finance by tuition, on each reading. -/
def Reading.tuitionCase : Reading → Student → Prop
  | .literal, s => s.route ≠ .progresses
  | .act, s => s.route = .repeats

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 67/20, 107/24", article }

/-- čl. 123 st. 1 tač. 1: tuition is the amount by which a full-time student enrolled under čl. 69 st. 3 "učestvuje u
sufinansiranju ukupnih troškova za jednu godinu studija, ako ne ispuni uslove za upis naredne godine studija, odnosno
ako obnavlja godinu".

Conditions encoded: within the budget quota, and the case of the reading. Compliant: the student pays tuition. -/
def tuition (r : Reading) : Norm Student Payment :=
  { source := src "čl. 123 st. 1 tač. 1"
    scope := fun s => s.budgetQuota = true ∧ r.tuitionCase s
    deontic := .duty fun _ p => p.paysTuition = true }

/-- čl. 123 st. 5: such students "finansiraju se iz budžeta Republike u prvoj i svakoj narednoj godini studija koju prvi
put upisuju"; čl. 125 st. 2 tač. 1: the budget co-finances "troškovi školarine u skladu sa članom 123. st. 5. i 6.".

Conditions encoded: within the budget quota, enrolling a year for the first time (progressing or carrying over, not
repeating). Compliant: the student pays no tuition. -/
def budgetFunded : Norm Student Payment :=
  { source := src "čl. 123 st. 5"
    scope := fun s => s.budgetQuota = true ∧ s.route ≠ .repeats
    deontic := .duty fun _ p => p.paysTuition = false }

/-- A budget student who earned 40 ECTS and enrols the second year carrying two courses (čl. 75 st. 2). -/
def carryOverStudent : Student := { budgetQuota := true, route := .carriesOver }

/-- On the literal reading the carry-over student falls under both and no payment honours both: the candidate's
collision. It rests on the reading the act does not bear. -/
theorem collide_literal : Collide (tuition .literal) budgetFunded carryOverStudent :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => Route.noConfusion h⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => Route.noConfusion h⟩,
    fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩

/-- On the act's reading tač. 1 governs only students who repeat, st. 5 only students who do not: no student falls
under both, so there is no collision in any situation. -/
theorem compatible (s : Student) : ¬ Collide (tuition .act) budgetFunded s :=
  fun ⟨⟨⟨_, hr⟩, _⟩, ⟨⟨_, hn⟩, _⟩, _⟩ => hn hr

/-- So, on the act's reading, there is no genuine conflict in any situation. -/
theorem no_genuine (s : Student) : ¬ GenuineConflictAt (tuition .act) budgetFunded s :=
  fun h => compatible s h.1

end BihLaw.Findings.Bih0338
