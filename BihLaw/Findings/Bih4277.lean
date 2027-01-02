import BihLaw.Defeasible

/-!
# BIH-4277: the same subject failed for the second year (Posavski kanton, Zakon o osnovnom školstvu čl. 52 st. 2) vs the remedial exam (čl. 53 st. 1, 2): no conflict

Text: Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21, 11/22, 14/22, 7/23, 7/24. Formalized in MH-3696.

* čl. 52 st. 2: 'Učenik ne može prijeći u viši razred ako ima ocjenu nedovoljan (1) iz istog predmeta, kao u prethodnoj godini i
  tada ponavlja posljednji razred koji je pohađao.'
* čl. 53 st. 1: 'Učenici V. do IX. razreda, koji na kraju nastavne godine imaju ocjenu nedovoljan (1) iz najviše dva nastavna
  predmeta, upućuju se na popravni ispit.' st. 2: 'Učenici koji ne pristupe polaganju popravnog ispita ili ne polože popravni ispit,
  ponavljaju razred.' st. 3: the exam is in August.
* čl. 50: 'Učenici koji na kraju školske godine imaju prolazne ocjene iz svakog nastavnog predmeta prelaze u viši razred.'
* čl. 38 st. 1: the school year ends on 31 August, so after the exam; the teaching year ends with the teaching (st. 6).

**Reading.** Čl. 52 st. 2 speaks of a pupil who *has* the failing grade when the move to the next grade is decided: for a pupil sent
to the remedial exam, the one who still has it afterwards. The act points there:
1. It names the moment where it means the end of the teaching year (čl. 52 st. 1, čl. 53 st. 1, 4). St. 2 names none.
2. By čl. 50 the move is decided on the grades at the end of the *school* year. A pupil who passed in August then has passing grades in
   every subject and moves up. Čl. 52 is an exception that widens čl. 50 ('Izuzetno … mogu prijeći i učenici …', with a failing grade,
   st. 4), and st. 2 is the limit of that widening. It does not take the move from a pupil with passing grades only.
3. A pupil who does not pass repeats under both articles.
This is an inference from the act's words: no clause says it. If st. 2 fixed the result at the end of the teaching year, the two
articles would collide and no rule would order them (`genuine_if_fixed_in_june`, a control).

Čl. 52 st. 2 keeps its use: it bars the council from moving up a pupil of grades I to V with a standing fail, which st. 1 would else
allow (`first_grades_bite`). BIH-0554 is not touched: there the council moves a pupil up with the fail standing, without the exam.

Modelling choices.
* Situation: a pupil at the end of the teaching year, as in BIH-0554.
* Conduct: what the school does, as a plan for each result of the exam: whether the pupil is sent to it, whether the pupil moves up
  after passing it, and whether the pupil moves up with the failing grade standing (exam not passed, not sat or not offered). So the
  result of the exam, which the school does not choose, is no part of the conduct.
* Čl. 52 st. 5 (pupils of grades I to V with developmental difficulties move up) is an exception of both norms.
-/

namespace BihLaw.Findings.Bih4277

/-- A pupil of a primary school at the end of the teaching year. -/
structure Pupil where
  /-- Grades I to IX as 1 to 9. -/
  grade : Nat
  /-- Subjects graded 'nedovoljan (1)' at the end of the teaching year. -/
  failing : Nat
  /-- One of them was failed in the year before too. -/
  sameSubject : Bool
  /-- 's teškoćama u razvoju' (čl. 52 st. 5) -/
  difficulties : Bool
  deriving Repr

/-- What the school does, for each result of the exam. -/
structure Plan where
  sentToExam : Bool
  /-- The pupil moves up after passing the exam in every failed subject. -/
  upIfPassed : Bool
  /-- The pupil moves up with a failing grade standing. -/
  upWithFail : Bool
  deriving DecidableEq, Repr

def source (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o osnovnom školstvu",
    gazette := "Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21, 11/22, 14/22, 7/23, 7/24", article }

/-- čl. 52 st. 5: 'Učenici od I. do V. razreda s teškoćama u razvoju ne ponavljaju razred, nego prelaze u viši razred'. -/
def difficultiesException : Exception Pupil :=
  { source := source "čl. 52 st. 5", holds := fun p => p.difficulties = true ∧ p.grade ≤ 5 }

/-- Conditions of čl. 52 st. 2: any grade, a failing grade in a subject failed in the year before too. -/
def RepeatedFail (p : Pupil) : Prop := 1 ≤ p.grade ∧ p.grade ≤ 9 ∧ 1 ≤ p.failing ∧ p.sameSubject = true

instance (p : Pupil) : Decidable (RepeatedFail p) := by unfold RepeatedFail; infer_instance

/-- Conditions of čl. 53 st. 1: grades V to IX, one or two failing grades. -/
def Remedial (p : Pupil) : Prop := 5 ≤ p.grade ∧ p.grade ≤ 9 ∧ 1 ≤ p.failing ∧ p.failing ≤ 2

instance (p : Pupil) : Decidable (Remedial p) := by unfold Remedial; infer_instance

/-- čl. 52 st. 2 with `content` as what it asks, so that the control can read it otherwise. -/
def repeatWith (content : Plan → Prop) : Norm Pupil Plan :=
  { source := source "čl. 52 st. 2", scope := RepeatedFail, exceptions := [difficultiesException],
    deontic := .duty fun _ c => content c }

/-- čl. 52 st. 2 as read here: no move up with the failing grade standing. -/
def repeatGrade : Norm Pupil Plan := repeatWith fun c => c.upWithFail = false

/-- čl. 53 st. 1, 2, with čl. 50: the pupil is sent to the exam, moves up after passing it, and repeats otherwise. -/
def remedialExam : Norm Pupil Plan :=
  { source := source "čl. 53 st. 1 i 2", scope := Remedial, exceptions := [difficultiesException],
    deontic := .duty fun _ c => c.sentToExam = true ∧ c.upIfPassed = true ∧ c.upWithFail = false }

/-- Sent to the exam; moves up if it is passed, repeats if not. -/
def examThenDecide : Plan := ⟨true, true, false⟩

/-- **No pupil is caught between the two**: the school sends the pupil to the exam and decides on its result. -/
theorem no_collision (p : Pupil) : ¬ Collide repeatGrade remedialExam p :=
  fun h => h.2.2 examThenDecide ⟨rfl, rfl, rfl, rfl⟩

theorem not_genuine : ¬ GenuineConflict repeatGrade remedialExam :=
  fun ⟨p, h, _⟩ => no_collision p h

/-! ## Controls -/

/-- A fifth-grader whose only failing grade is in mathematics, failed in the fourth grade too. -/
def witness : Pupil := ⟨5, 1, true, false⟩

/-- The pupil is under both articles, so the rejection does not rest on separate scopes. -/
theorem both_apply : repeatGrade.applies witness ∧ remedialExam.applies witness := by
  refine ⟨⟨(by decide : RepeatedFail witness), ?_⟩, ⟨(by decide : Remedial witness), ?_⟩⟩ <;>
  · intro e he
    simp only [repeatGrade, repeatWith, remedialExam, List.mem_singleton] at he
    subst he
    simp [difficultiesException, witness]

/-- čl. 52 st. 2 read as fixing the result at the end of the teaching year: no move up, whatever the exam brings. -/
def repeatAtOnce : Norm Pupil Plan := repeatWith fun c => c.upIfPassed = false ∧ c.upWithFail = false

/-- On that reading the two collide, and no rule orders them: one act, and the conditions cross (a third-grader is only under čl. 52, a
first failure only under čl. 53). -/
theorem genuine_if_fixed_in_june : GenuineConflict repeatAtOnce remedialExam :=
  ⟨witness, ⟨both_apply.1, both_apply.2, fun c hc => by
      have h1 : c.upIfPassed = false := hc.1.1
      have h2 : c.upIfPassed = true := hc.2.2.1
      rw [h1] at h2; exact Bool.noConfusion h2⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨3, 1, true, false⟩) (by decide : RepeatedFail ⟨3, 1, true, false⟩)
        (by decide : ¬ Remedial ⟨3, 1, true, false⟩))
      (not_moreSpecific_of (t := ⟨7, 1, false, false⟩) (by decide : Remedial ⟨7, 1, false, false⟩)
        (by decide : ¬ RepeatedFail ⟨7, 1, false, false⟩))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- čl. 52 st. 2 still forbids something as read here: moving up a third-grader with the same subject failed again, which čl. 52
st. 1 would else let the council do. -/
theorem first_grades_bite :
    RepeatedFail ⟨3, 1, true, false⟩ ∧ ¬ Remedial ⟨3, 1, true, false⟩ ∧ ∃ c : Plan, ¬ c.upWithFail = false :=
  ⟨by decide, by decide, ⟨false, false, true⟩, by decide⟩

end BihLaw.Findings.Bih4277
