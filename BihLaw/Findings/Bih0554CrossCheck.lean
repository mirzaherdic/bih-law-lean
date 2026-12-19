import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0554, cross-check (MH-606)

Second formalization, written without reading `BihLaw.Findings.Bih0554` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**The act.** Zakon o osnovnom školstvu (Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21,
11/22, 14/22, 7/23, 7/24):

* čl. 50 st. 1: "Učenici koji na kraju školske godine imaju prolazne ocjene iz svakog nastavnog predmeta
  prelaze u viši razred."
* čl. 52 st. 1: "Izuzetno od odredbe članka 50. ovoga Zakona, u viši razred mogu prijeći i učenici od I. do
  V. razreda koji na kraju nastavne godine iz najviše jednog nastavnog predmeta imaju ocjenu nedovoljan
  (1)." A permission. Its 'Izuzetno od' names čl. 50 only, not čl. 53, so it is no priority clause between
  the two norms modelled here (`overrides` left empty).
* čl. 52 st. 2: "Učenik ne može prijeći u viši razred ako ima ocjenu nedovoljan (1) iz istog predmeta, kao
  u prethodnoj godini i tada ponavlja posljednji razred koji je pohađao." An exception to st. 1.
* čl. 52 st. 3: "Odluku o prelasku učenika u viši razred iz stavka 1. ovoga članka donosi, na prijedlog
  razrednog učitelja, učiteljsko vijeće." The class teacher's proposal is a condition of the permission; the
  conduct is the teachers' council's decision.
* čl. 52 st. 4: "Učenicima koji su prešli u viši razred s nedovoljnom ocjenom priznaje se da su završili
  razred.": the pupil moves up with the failing grade, without any exam.
* čl. 52 st. 5: pupils "od I. do V. razreda s teškoćama u razvoju ne ponavljaju razred, nego prelaze u viši
  razred …". Read as an exception to the remedial-exam rule for those pupils (it takes the repeating, and
  so the exam's sanction, away); the witness has no developmental difficulties.
* čl. 53 st. 1: "Učenici V. do IX. razreda, koji na kraju nastavne godine imaju ocjenu nedovoljan (1) iz
  najviše dva nastavna predmeta, upućuju se na popravni ispit." A duty: the pupil is sent to a remedial
  exam (read: with at least one failing grade, as the exam is for the failed subjects).
* čl. 53 st. 2: "Učenici koji ne pristupe polaganju popravnog ispita ili ne polože popravni ispit, ponavljaju
  razred." So the pupil does not move up at the end of the school year without the exam.

**The conduct.** What happens to the pupil at the end of the teaching year: moves up with the failing grade
(čl. 52), is sent to a remedial exam (čl. 53 st. 1), or repeats.

**Priority.** One act, one legal order and rank: *posterior* does not apply; neither norm's conditions are
narrower than the other's (grades I–V with at most one failing grade against grades V–IX with one or two),
and neither text says which prevails, so the collision in grade V is genuine
(`unsettled_within_act_of_incomparable`).
-/

namespace BihLaw.Findings.Bih0554CrossCheck

open BihLaw

/-- A pupil of a primary school of Županija Posavska at the end of the teaching year. -/
structure Situation where
  /-- the grade (razred) the pupil attended, 1 to 9 -/
  grade : Nat
  /-- the number of subjects with the grade "nedovoljan (1)" at the end of the teaching year -/
  fails : Nat
  /-- a failing grade in the same subject as in the previous year (čl. 52 st. 2) -/
  sameSubjectAsLastYear : Bool
  /-- a pupil with developmental difficulties (čl. 52 st. 5) -/
  developmentalDifficulties : Bool
  /-- the class teacher proposed moving the pupil up (čl. 52 st. 3) -/
  teacherProposed : Bool
  deriving Repr, DecidableEq

/-- What happens to the pupil. -/
inductive Outcome where
  | movesUpWithFail
  | remedialExam
  | repeats
  deriving Repr, DecidableEq

structure Conduct where
  outcome : Outcome
  deriving Repr, DecidableEq

def zos (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o osnovnom školstvu",
    gazette := "Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21, 11/22, 14/22, 7/23, 7/24",
    article }

/-- čl. 52 st. 2: no moving up with a failing grade in the same subject as the year before. -/
def sameSubject : Exception Situation :=
  { source := zos "čl. 52 st. 2", holds := fun s => s.sameSubjectAsLastYear = true }

/-- čl. 52 st. 1 and 3: "u viši razred mogu prijeći i učenici od I. do V. razreda koji na kraju nastavne
godine iz najviše jednog nastavnog predmeta imaju ocjenu nedovoljan (1)", by decision of the teachers'
council "na prijedlog razrednog učitelja". Conditions: grade I–V, at most one failing grade, the class
teacher's proposal. Exception: st. 2. Allows: moving up with the failing grade. -/
def mayMoveUp : Norm Situation Conduct :=
  { source := zos "čl. 52 st. 1",
    scope := fun s => 1 ≤ s.grade ∧ s.grade ≤ 5 ∧ s.fails ≤ 1 ∧ s.teacherProposed = true,
    exceptions := [sameSubject],
    deontic := .permission fun _ c => c.outcome = .movesUpWithFail }

/-- čl. 52 st. 5: pupils of grades I–V with developmental difficulties do not repeat. -/
def difficulties : Exception Situation :=
  { source := zos "čl. 52 st. 5",
    holds := fun s => s.grade ≤ 5 ∧ s.developmentalDifficulties = true }

/-- čl. 53 st. 1 and 2: "Učenici V. do IX. razreda, koji na kraju nastavne godine imaju ocjenu nedovoljan
(1) iz najviše dva nastavna predmeta, upućuju se na popravni ispit"; failing it, they repeat. Conditions:
grade V–IX, one or two failing grades. Exception: čl. 52 st. 5. Compliant: sent to the remedial exam. -/
def remedialExam : Norm Situation Conduct :=
  { source := zos "čl. 53 st. 1",
    scope := fun s => 5 ≤ s.grade ∧ s.grade ≤ 9 ∧ 1 ≤ s.fails ∧ s.fails ≤ 2,
    exceptions := [difficulties],
    deontic := .duty fun _ c => c.outcome = .remedialExam }

/-- The witness: a fifth-grader with one failing grade (mathematics), who passed mathematics in grade IV,
has no developmental difficulties, and whom the class teacher proposes to move up. -/
def witness : Situation :=
  { grade := 5, fails := 1, sameSubjectAsLastYear := false, developmentalDifficulties := false,
    teacherProposed := true }

theorem permission_applies : mayMoveUp.applies witness := by
  refine ⟨by simp [mayMoveUp, remedialExam, witness], ?_⟩
  intro e he
  simp only [mayMoveUp, List.mem_singleton] at he
  subst he
  simp [sameSubject, witness]

theorem duty_applies : remedialExam.applies witness := by
  refine ⟨by simp [mayMoveUp, remedialExam, witness], ?_⟩
  intro e he
  simp only [remedialExam, List.mem_singleton] at he
  subst he
  simp [difficulties, witness]

/-- Moving up with the failing grade is allowed by čl. 52 and is not what čl. 53 requires. -/
theorem clash : Deontic.Clash mayMoveUp.deontic remedialExam.deontic witness :=
  ⟨⟨.movesUpWithFail⟩, rfl, by decide⟩

/-- A third-grader with one failing grade falls under čl. 52 only. -/
def lowerGrade : Situation := { witness with grade := 3 }

/-- A seventh-grader with one failing grade falls under čl. 53 only. -/
def upperGrade : Situation := { witness with grade := 7 }

theorem incomparable :
    ¬ MoreSpecific mayMoveUp remedialExam ∧ ¬ MoreSpecific remedialExam mayMoveUp :=
  ⟨not_moreSpecific_of (t := lowerGrade) (by simp [mayMoveUp, remedialExam, witness, lowerGrade, upperGrade]) (by simp [mayMoveUp, remedialExam, witness, lowerGrade, upperGrade]),
    not_moreSpecific_of (t := upperGrade)
      (by simp [mayMoveUp, remedialExam, witness, lowerGrade, upperGrade]) (by simp [mayMoveUp, remedialExam, witness, lowerGrade, upperGrade])⟩

/-- A fifth-grader with one failing grade, not in the subject failed the year before, without
developmental difficulties, whom the class teacher proposes to move up: čl. 52 st. 1 and 3 let the
teachers' council move the pupil up to grade VI with the failing grade; čl. 53 st. 1 and 2 send the pupil
to a remedial exam and, failing it, make the pupil repeat grade V. One act, conditions that cross, no
clause on priority: genuine. -/
theorem conflict : GenuineConflict mayMoveUp remedialExam :=
  ⟨witness, ⟨permission_applies, duty_applies, clash⟩,
    unsettled_within_act_of_incomparable rfl incomparable.1 incomparable.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0554CrossCheck
