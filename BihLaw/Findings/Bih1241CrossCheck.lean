import BihLaw.Defeasible

/-!
# BIH-1241, cross-check (MH-1259)

Second formalization, written from the claim and the text in `corpus/` only, before the first one was opened.

**Cantonal law** (Kanton 10, Zakon o predškolskom odgoju i obrazovanju u Hercegbosanskoj županiji):

* čl. 9: "U godini prije polaska u osnovnu školu predškolski odgoj (program "predškole") obavezan je za svu djecu
  predškolskog uzrasta, a provodit će ga nastavnici predškolskog odgoja, ili posebno educirani nastavnici razredne
  nastave ukoliko se isti realizira pri osnovnoj školi."
* čl. 29 st. 2: the programme is carried out "u predškolskim ustanovama, ili pri osnovnim školama".

**State law** (Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini):

* čl. 29 st. 2: "Različite programe predškolskog odgoja i obrazovanja u javnom i privatnom sektoru realiziraju
  odgajatelji, specijalizirani stručnjaci različitih profila (pedagozi, specijalni pedagozi, logopedi, psiholozi,
  ljekari, socijalni radnici) s visokom stručnom spremom."
* čl. 30: persons "s visokom, višom i srednjom stručnom spremom vaspitno-obrazovnog i medicinskog smjera" may take
  part "u svojstvu asistenta i volontera".
* čl. 54 st. 1: educators must have "visoku stručnu spremu u oblasti predškolskog odgoja"; st. 2 keeps educators with
  more than 20 years of service and lower education; st. 3 leaves a transitional period for staff in post to the cantons.
* čl. 16 st. 1: the year before school is compulsory "predškolski odgoj i obrazovanje".

**Readings.** (1) Čl. 9 permits its second group to carry the programme out at a primary school. (2) State čl. 29 st. 2
is a closed list: it names the six specialisms, and čl. 30 gives everybody else of educational orientation, those with
higher education included, only the part of assistant or volunteer. A class teacher is on neither side of the list, and
'posebno educirani' is not a degree in preschool education. (3) Čl. 29 st. 2 reaches the programme also at a primary
school: it speaks of preschool programmes in the public and private sector, not of preschool institutions, and čl. 16
makes this year preschool education. Were it confined to preschool institutions (čl. 18 st. 1, čl. 23), nothing would
collide (`no_collision_if_institutions_only`).
-/

namespace BihLaw.Findings.Bih1241CrossCheck

inductive Profile where
  /-- educator with higher education in preschool education -/
  | educator
  /-- one of the six specialists of state čl. 29 st. 2, with higher education -/
  | listedSpecialist
  /-- 'nastavnik razredne nastave', without a degree of the two kinds above -/
  | classTeacher
  | other
  deriving DecidableEq

inductive Part where
  /-- carries the programme out ('provodi', 'realizira') -/
  | carriesOut
  | assistantOrVolunteer
  deriving DecidableEq

/-- The running of the programme of the year before school in Kanton 10. -/
structure Situation where
  /-- 'pri osnovnoj školi'; otherwise in a preschool institution -/
  atPrimarySchool : Bool
  /-- the person is an educator with more than 20 years of service and viša or secondary education -/
  longServingEducator : Bool
  /-- the person was in post in 2007 and is in the transitional period the canton set -/
  transitionalStaff : Bool

/-- Who takes part, and as what. -/
structure Conduct where
  person : Profile
  part : Part

def law (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law
    act := "Zakon o predškolskom odgoju i obrazovanju u Hercegbosanskoj županiji"
    gazette := "Narodne novine Hercegbosanske županije 8/09", article }

def framework (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 88/07", article }

/-- The act does not say what training makes a class teacher 'posebno educiran'. -/
def speciallyEducated : OpenTerm Situation where
  term := "posebno educirani"
  source := law "čl. 9"
  decidedBy := "the primary school that engages the teacher, under the supervision of the cantonal Ministry"
  why := "the act does not say which training, how long or by whom"

/-- Čl. 9: where the programme runs at a primary school, a specially educated class teacher may carry it out. -/
def cantonTeacher : Norm Situation Conduct where
  source := law "čl. 9"
  enacted := 20091031
  scope := fun s => s.atPrimarySchool = true ∧ speciallyEducated.Holds s
  deontic := .permission fun _ c => c.person = .classTeacher ∧ c.part = .carriesOut

/-- Čl. 29 st. 2 with čl. 30: whoever carries out a preschool programme is an educator or a listed specialist; others
take part as assistants or volunteers. `reach` is where the rule governs. -/
def stateListOn (reach : Situation → Prop) : Norm Situation Conduct where
  source := framework "čl. 29 st. 2"
  enacted := 20071121
  scope := reach
  exceptions := [
    { source := framework "čl. 54 st. 2", holds := fun s => s.longServingEducator = true },
    { source := framework "čl. 54 st. 3", holds := fun s => s.transitionalStaff = true }]
  deontic := .duty fun _ c => c.part = .carriesOut → c.person = .educator ∨ c.person = .listedSpecialist

/-- Every preschool programme (reading 3). -/
def stateList : Norm Situation Conduct := stateListOn fun _ => True

/-- The programme at a primary school, run by a person outside the transitional rules. -/
def witness : Situation := ⟨true, false, false⟩

/-- Witness: a primary school in Kanton 10 runs the programme and gives it to a class teacher it determines to be
specially educated, who never worked in a preschool institution. Čl. 9 allows that; under state čl. 29 st. 2 and čl. 30
that teacher could only assist. Different legal orders, no clause that yields. -/
theorem conflict (h : Determined [speciallyEducated] witness) : GenuineConflict cantonTeacher stateList := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (List.mem_singleton.mpr rfl)⟩, ⟨trivial, ?_⟩,
    ⟨.classTeacher, .carriesOut⟩, ⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he
    simp only [stateList, stateListOn, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl <;> simp [witness]
  · intro hd
    rcases hd rfl with h | h <;> exact absurd h (by decide)

/-- On the reading that čl. 29 st. 2 binds only preschool institutions, nothing collides. -/
theorem no_collision_if_institutions_only (s : Situation) :
    ¬ Collide cantonTeacher (stateListOn fun s => s.atPrimarySchool = false) s :=
  fun h => Bool.noConfusion (h.1.1.1.symm.trans h.2.1.1)

end BihLaw.Findings.Bih1241CrossCheck
