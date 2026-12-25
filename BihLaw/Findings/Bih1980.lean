import BihLaw.Defects

/-!
# BIH-1980: a registrar appointed with under six months of work experience must pass the exam within six months of the appointment, but is admitted to it only with one year of experience (FBiH Pravilnik o postupku polaganja i sadržaju posebnog stručnog ispita za matičara čl. 2 st. 2, 3, čl. 6 st. 4)

Službene novine Federacije BiH 83/14, 101/14, 32/17. Formalized in MH-1422.

* Čl. 2 st. 2: 'Obavezi polaganja posebnog ispita podliježu sva lica srednje, više i visoke stručne spreme, … koja obavljaju poslove iz stava 1.
  ovog člana i koja imaju najmanje jednu godinu radnog iskustva.'
* Čl. 2 st. 3: the exam may be taken before employment 'ili nakon zasnivanja radnog odnosa i raspoređivanja i postavljenja na radno mjesto
  matičara, s tim što se u ovom slučaju ispit mora položiti u roku od šest mjeseci od dana postavljenja na radno mjesto matičara.'
* Čl. 6 st. 3: the candidate encloses '2) dokaz o radnom iskustvu'. St. 4: the minister admits the candidate 'koji ispunjava uvjete za polaganje
  ispita iz člana 2. ovog pravilnika' and refuses the one 'koji ne ispunjava propisane uvjete'.

**One year is a condition for admission.** Čl. 2 st. 2 speaks of who is bound to take the exam, but čl. 6 st. 4 makes the conditions of čl. 2
conditions for taking it, and čl. 6 st. 3 tač. 2 has the experience proved with the application; no other provision of čl. 2 needs that proof.
If experience were no condition of admission, the duty could be met (`meetable_if_no_condition`).

**Who is bound.** Two readings, and the duty is impossible on both. As čl. 2 st. 2 is worded, the registrar is bound only once there is a year of
experience; for somebody appointed with under six months that day comes after the six months from the appointment have run out (`defect`). If
instead st. 3 binds every appointed registrar from the first day, nobody with under six months can be admitted in time
(`defect_if_bound_from_appointment`). The time limit is counted 'od dana postavljenja'; counted from the day of the full year it could be met
(`meetable_if_counted_from_the_year`), which the text does not say.

**The case is possible.** The general conditions for an employee (Zakon o namještenicima u organima državne službe čl. 24) ask for no experience.
A person in a first job is taken on as a trainee for six or nine months (čl. 37), and so mostly escapes; one with a short earlier job does not.
If the appointment is counted only from the confirmation after three months of probation (čl. 28 st. 4), the witness still has only four months
then. That the registers law wants the exam before the appointment (BIH-1978) is another defect: the rulebook expressly provides for this case.
-/

namespace BihLaw.Findings.Bih1980

open BihLaw

/-- A person appointed registrar without having passed the exam, some time after the appointment. Whole months. -/
structure Registrar where
  /-- secondary, higher or university education (čl. 2 st. 2) -/
  qualified : Bool
  /-- assigned and appointed to the post without the exam passed before (čl. 2 st. 3, second case) -/
  appointedWithoutExam : Bool
  /-- work experience on the day of the appointment -/
  experienceAtAppointment : Nat
  /-- time since the appointment, at the registrar's work throughout -/
  monthsInPost : Nat
  deriving Repr

/-- Čl. 6 st. 4 with čl. 2 st. 2: `m` months after the appointment the minister may admit the person: qualified, with a year of experience, the
time in the post counted in full. -/
def Admissible (r : Registrar) (m : Nat) : Prop := r.qualified = true ∧ 12 ≤ r.experienceAtAppointment + m

def src : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o postupku polaganja i sadržaju posebnog stručnog ispita za matičara",
    gazette := "Službene novine Federacije BiH 83/14, 101/14, 32/17", article := "čl. 2 st. 3" }

/-- Čl. 2 st. 3 with st. 2 (quoted above). Conditions encoded: appointed without the exam; does a registrar's work (every situation); qualified;
at least one year of experience by now. Complying (conduct: how many months after the appointment the exam is passed): within six months, and at a
time when the person may be admitted to it (čl. 6 st. 4). -/
def passInTime : Norm Registrar Nat :=
  { source := src
    enacted := 20141018
    scope := fun r => r.appointedWithoutExam = true ∧ r.qualified = true ∧ 12 ≤ r.experienceAtAppointment + r.monthsInPost
    deontic := .duty fun r m => m ≤ 6 ∧ Admissible r m }

/-- Čl. 2 st. 3 if it binds every registrar appointed without the exam, from the first day. -/
def passInTimeAll : Norm Registrar Nat :=
  { passInTime with scope := fun r => r.appointedWithoutExam = true ∧ r.qualified = true }

/-- Nobody appointed with under six months of experience can comply. -/
theorem no_time_complies (r : Registrar) (h : r.experienceAtAppointment < 6) (m : Nat) : ¬ (m ≤ 6 ∧ Admissible r m) := by
  intro ⟨h1, _, h2⟩
  omega

/-- Appointed with one month of experience, eleven months ago. -/
def witness : Registrar :=
  { qualified := true, appointedWithoutExam := true, experienceAtAppointment := 1, monthsInPost := 11 }

/-- The witness in words: a person with one month of work experience is appointed registrar without the exam. The exam must be passed within
six months; at their end the registrar has seven months of experience and the minister has to refuse admission to anybody with under a year. When
the year is full, eleven months after the appointment, the registrar is bound to have passed an exam that could not be taken in time. -/
theorem defect : ImpossibleDuty passInTime :=
  ⟨witness, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, no_time_complies witness (by decide)⟩

/-- The same on the other reading of who is bound, already on the day of the appointment. -/
theorem defect_if_bound_from_appointment : ImpossibleDuty passInTimeAll :=
  ⟨{ witness with monthsInPost := 0 }, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, no_time_complies _ (by decide)⟩

/-- Control: with six months of experience or more at the appointment the duty can be met, at the latest in the sixth month. -/
theorem met_from_six_months (r : Registrar) (hq : r.qualified = true) (h : 6 ≤ r.experienceAtAppointment) :
    ¬ ImpossibleDutyAt passInTime r :=
  fun hi => hi.2 6 ⟨Nat.le_refl 6, hq, by omega⟩

/-- A reading **not** taken: experience is no condition of admission. -/
def passInTimeNoCondition : Norm Registrar Nat :=
  { passInTime with deontic := .duty fun r m => m ≤ 6 ∧ r.qualified = true }

theorem meetable_if_no_condition : ¬ ImpossibleDuty passInTimeNoCondition :=
  not_impossibleDuty_of_meetable (n := passInTimeNoCondition) rfl fun _ h => ⟨0, by omega, h.1.2.1⟩

/-- A reading **not** taken: for a person appointed with less than a year of experience the six months run from the day the year is full. -/
def passInTimeFromYear : Norm Registrar Nat :=
  { passInTime with deontic := .duty fun r m => m ≤ (12 - r.experienceAtAppointment) + 6 ∧ Admissible r m }

theorem meetable_if_counted_from_the_year : ¬ ImpossibleDuty passInTimeFromYear :=
  not_impossibleDuty_of_meetable (n := passInTimeFromYear) rfl
    fun r h => ⟨12 - r.experienceAtAppointment, by omega, h.1.2.1, by omega⟩

end BihLaw.Findings.Bih1980
