import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0698: A second- or third-grader with three or more failing grades: moved up (ZDK Zakon o osnovnoj školi čl. 53 st. 2) vs sent to repeat the grade (čl. 53 st. 5)

Formalized in MH-747.

Zakon o osnovnoj školi (Službene novine Zeničko-dobojskog kantona 3/18), čl. 53:
* st. 1: pupils of grades VI–VIII with one or two failing grades, and pupils of grade IX, go to the make-up exam.
* st. 2: 'Učenici I razreda čija postignuća na osnovu opisnog ocjenjivanja na kraju nastavne godine nisu zadovoljavajuća,
  odnosno učenici II i III razreda koji na kraju nastavne godine imaju jednu ili više ocjena nedovoljan (1) prevode se u
  naredni razred.'
* st. 3: pupils of grades IV and V with one or two failing grades move up.
* st. 4: 'Učenik iz stava (2) i (3) ovog člana, koji po treći put stekne uslov za prevođenje u naredni razred ponavlja
  razred koji je posljednji pohađao.'
* st. 5: 'Učenik koji na kraju drugog polugodišta ima tri i više nedovoljnih ocjena i učenik koji ne položi popravni
  ispit upućuje se da ponovi razred.'
* st. 6 and 7: a ninth-grader 'ne ponavlja razred već završava započeto obrazovanje' by exams under the law on adult
  education.

Modelling choices.
* Situation: a pupil of a regular primary school at the end of the teaching year. 'Na kraju nastavne godine' (st. 2) and
  'na kraju drugog polugodišta' (st. 5) are one moment: teaching runs by half-years (čl. 30 st. 2), and the second ends
  the teaching year. Parallel music schools (st. 8) are not modelled.
* Conduct: whether the pupil moves up to the next grade (`Bool`).
* St. 2 carries both its limbs (grade I on descriptive assessment, čl. 50 st. 3; grades II and III on failing grades);
  st. 4 is its `Exception`. St. 5 carries both its limbs, joined by 'i' as a list of two groups of pupils; st. 6 and 7
  are its `Exception`s, since they say the ninth-grader does not repeat.
* Priority: one act, so no posterior; no clause of st. 2 or st. 5 names the other; the conditions cross (one failing
  grade in grade III is only under st. 2, three in grade VII only under st. 5), so specialis does not decide.
* The harmonizing reading, that 'jednu ili više' was meant to take grades II and III out of st. 5 altogether, is not
  written in the article, which does say 'ne ponavlja razred' where it takes grade IX out (st. 6, 7).
-/

namespace BihLaw.Findings.Bih0698

/-- A pupil of a regular primary school of Zeničko-dobojski kanton at the end of the teaching year. -/
structure Pupil where
  /-- The grade attended (I–IX as 1–9). -/
  grade : Nat
  /-- The number of subjects graded 'nedovoljan (1)'. -/
  failing : Nat
  /-- Grade I: achievements on the descriptive assessment are not satisfactory (st. 2, first limb). -/
  unsatisfactoryDescriptive : Bool
  /-- The pupil sat a make-up exam and did not pass it (st. 5, second limb). -/
  failedMakeUpExam : Bool
  /-- The pupil meets the condition for being moved up under st. 2 or 3 for the third time (st. 4). -/
  thirdTime : Bool
  deriving Repr

def zdkSource (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o osnovnoj školi",
    gazette := "Službene novine Zeničko-dobojskog kantona 3/18",
    article := article }

/-- The conditions of čl. 53 st. 2. -/
def moveUpScope (p : Pupil) : Prop :=
  (p.grade = 1 ∧ p.unsatisfactoryDescriptive = true) ∨ ((p.grade = 2 ∨ p.grade = 3) ∧ 1 ≤ p.failing)

instance (p : Pupil) : Decidable (moveUpScope p) := by unfold moveUpScope; infer_instance

/-- The conditions of čl. 53 st. 5. -/
def repeatScope (p : Pupil) : Prop := 3 ≤ p.failing ∨ p.failedMakeUpExam = true

instance (p : Pupil) : Decidable (repeatScope p) := by unfold repeatScope; infer_instance

/-- čl. 53 st. 4: the pupil 'koji po treći put stekne uslov za prevođenje u naredni razred ponavlja razred'. -/
def thirdTimeRepeats : Exception Pupil :=
  { source := zdkSource "čl. 53 st. 4"
    holds := fun p => p.thirdTime = true }

/-- čl. 53 st. 2: 'učenici II i III razreda koji na kraju nastavne godine imaju jednu ili više ocjena nedovoljan (1)
prevode se u naredni razred' (and first-graders with unsatisfactory achievements).

Exception: st. 4. Compliant: the pupil moves up. -/
def moveUp : Norm Pupil Bool :=
  { source := zdkSource "čl. 53 st. 2"
    scope := moveUpScope
    exceptions := [thirdTimeRepeats]
    deontic := .duty fun _ up => up = true }

/-- čl. 53 st. 6: a ninth-grader with one or two failing final grades, or who does not pass or sit the make-up exam, 'ne
ponavlja razred'. -/
def ninthGradeExam : Exception Pupil :=
  { source := zdkSource "čl. 53 st. 6"
    holds := fun p => p.grade = 9 ∧ ((1 ≤ p.failing ∧ p.failing ≤ 2) ∨ p.failedMakeUpExam = true) }

/-- čl. 53 st. 7: a ninth-grader with more than two failing final grades 'ne ponavlja razred'. -/
def ninthGradeMany : Exception Pupil :=
  { source := zdkSource "čl. 53 st. 7"
    holds := fun p => p.grade = 9 ∧ 2 < p.failing }

/-- čl. 53 st. 5: 'Učenik koji na kraju drugog polugodišta ima tri i više nedovoljnih ocjena i učenik koji ne položi
popravni ispit upućuje se da ponovi razred.'

Exceptions: st. 6 and 7. Compliant: the pupil does not move up. -/
def repeatGrade : Norm Pupil Bool :=
  { source := zdkSource "čl. 53 st. 5"
    scope := repeatScope
    exceptions := [ninthGradeExam, ninthGradeMany]
    deontic := .duty fun _ up => up = false }

/-- Witness: a third-grader with 'nedovoljan (1)' in three subjects at the end of the teaching year, who has never before
met the condition of st. 2 or 3. -/
def witness : Pupil :=
  { grade := 3, failing := 3, unsatisfactoryDescriptive := false, failedMakeUpExam := false, thirdTime := false }

theorem moveUp_applies : moveUp.applies witness := by
  refine ⟨(by decide : moveUpScope witness), ?_⟩
  intro e he
  simp only [moveUp, List.mem_singleton] at he
  subst he
  simp [thirdTimeRepeats, witness]

theorem repeat_applies : repeatGrade.applies witness := by
  refine ⟨(by decide : repeatScope witness), ?_⟩
  intro e he
  simp only [repeatGrade, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with he | he <;> subst he <;> simp [ninthGradeExam, ninthGradeMany, witness]

/-- A third-grader with one failing grade: only st. 2 reaches the pupil. -/
def oneFailing : Pupil := { witness with failing := 1 }

/-- A seventh-grader with three failing grades: only st. 5 reaches the pupil. -/
def seventhGrader : Pupil := { witness with grade := 7 }

/-- The third-grader has 'jednu ili više' failing grades, so st. 2 moves the pupil up; the pupil has 'tri i više', so
st. 5 makes the pupil repeat the grade. No conduct honours both. One act, no clause between the paragraphs, and the
conditions cross: genuine. -/
theorem conflict : GenuineConflict moveUp repeatGrade :=
  ⟨witness, ⟨moveUp_applies, repeat_applies, fun c ⟨h1, h2⟩ => by
      simp only at h1 h2; rw [h1] at h2; exact Bool.noConfusion h2⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := oneFailing) (by decide : moveUpScope oneFailing)
        (by decide : ¬ repeatScope oneFailing))
      (not_moreSpecific_of (t := seventhGrader) (by decide : repeatScope seventhGrader)
        (by decide : ¬ moveUpScope seventhGrader))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: with two failing grades only st. 2 governs the third-grader. -/
theorem no_collision_two_failing : ¬ Collide moveUp repeatGrade { witness with failing := 2 } := by
  intro ⟨_, ⟨h, _⟩, _⟩
  exact (by decide : ¬ repeatScope { witness with failing := 2 }) h

/-- Control: a pupil who meets the condition for the third time repeats under st. 4 too; st. 2 does not govern. -/
theorem no_collision_third_time : ¬ Collide moveUp repeatGrade { witness with thirdTime := true } := by
  intro ⟨⟨_, hall⟩, _⟩
  exact hall thirdTimeRepeats (List.mem_singleton.mpr rfl) rfl

/-- Control: a fourth-grader with three failing grades is outside st. 2 (and st. 3 stops at two). -/
theorem no_collision_fourth_grade : ¬ Collide moveUp repeatGrade { witness with grade := 4 } := by
  intro ⟨⟨h, _⟩, _⟩
  exact (by decide : ¬ moveUpScope { witness with grade := 4 }) h

end BihLaw.Findings.Bih0698
