import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0554: A fifth-grader with one failing grade: may move up to the sixth grade on the teachers' council's decision (Zakon o osnovnom školstvu čl. 52 st. 1, 3) vs must sit a remedial exam and, failing it, repeat the year (čl. 53 st. 1, 2)

Formalized in MH-600.

Zakon o osnovnom školstvu (Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21, 11/22, 14/22, 7/23, 7/24;
čl. 50–53 as in the consolidated text 12/19, not amended later):
* čl. 50: 'Učenici koji na kraju školske godine imaju prolazne ocjene iz svakog nastavnog predmeta prelaze u viši
  razred.'
* čl. 52 st. 1: 'Izuzetno od odredbe članka 50. ovoga Zakona, u viši razred mogu prijeći i učenici od I. do V. razreda
  koji na kraju nastavne godine iz najviše jednog nastavnog predmeta imaju ocjenu nedovoljan (1).' st. 2: 'Učenik ne može
  prijeći u viši razred ako ima ocjenu nedovoljan (1) iz istog predmeta, kao u prethodnoj godini i tada ponavlja
  posljednji razred koji je pohađao.' st. 3: 'Odluku o prelasku učenika u viši razred iz stavka 1. ovoga članka donosi,
  na prijedlog razrednog učitelja, učiteljsko vijeće.' st. 4: 'Učenicima koji su prešli u viši razred s nedovoljnom
  ocjenom priznaje se da su završili razred.' st. 5: pupils 'od I. do V. razreda s teškoćama u razvoju ne ponavljaju
  razred, nego prelaze u viši razred'.
* čl. 53 st. 1: 'Učenici V. do IX. razreda, koji na kraju nastavne godine imaju ocjenu nedovoljan (1) iz najviše dva
  nastavna predmeta, upućuju se na popravni ispit.' st. 2: 'Učenici koji ne pristupe polaganju popravnog ispita ili ne
  polože popravni ispit, ponavljaju razred.' st. 3: the exam is in August.

Modelling choices.
* Situation: a pupil of a primary school of the canton at the end of the teaching year ('na kraju nastavne godine', the
  moment both articles take): the grade (I–IX as 1–9), the number of subjects graded 'nedovoljan (1)', whether one of
  them was also failed the year before (čl. 52 st. 2), and whether the pupil has developmental difficulties (čl. 52
  st. 5).
* Conduct: whether the pupil moves up to the next grade with the failing grade standing, without passing a remedial
  exam (`movesUpWithFail`; čl. 52 st. 4 'prešli u viši razred s nedovoljnom ocjenom').
* čl. 52 st. 1 with st. 3: a permission (the teachers' council decides, 'mogu prijeći') for pupils of grades I–V with a
  failing grade in exactly one subject ('iz najviše jednog … imaju ocjenu nedovoljan': at least one failing grade, else
  čl. 50 applies, and at most one). St. 2 is its `Exception`. 'Izuzetno od odredbe članka 50.' names čl. 50 only, so it
  sets no priority over čl. 53 (`overrides` left empty).
* čl. 53 st. 1 with st. 2: a duty for pupils of grades V–IX with one or two failing grades: they go to the remedial exam
  and repeat unless they pass it, so they do not move up with the failing grade standing. čl. 52 st. 5 (pupils of
  grades I–V with developmental difficulties move up) is read as its `Exception`; this only narrows the duty, and the
  witness has no such difficulties.
* Priority: one act (the same `source.act`), so no posterior; no express clause between the two; specialis does not
  decide because the conditions cross (grades I–IV only in čl. 52; grades VI–IX and two failing grades only in čl. 53):
  `unsettled_within_act_of_incomparable`.
-/

namespace BihLaw.Findings.Bih0554

/-- A pupil of a primary school of Županija Posavska at the end of the teaching year. -/
structure Pupil where
  /-- The grade attended (I–IX as 1–9). -/
  grade : Nat
  /-- The number of subjects graded 'nedovoljan (1)' at the end of the teaching year. -/
  failing : Nat
  /-- One failing grade is in the same subject as in the year before (čl. 52 st. 2). -/
  sameSubjectAsLastYear : Bool
  /-- The pupil has developmental difficulties ('s teškoćama u razvoju', čl. 52 st. 5). -/
  developmentalDifficulties : Bool
  deriving Repr

def zpSource (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o osnovnom školstvu",
    gazette := "Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21, 11/22, 14/22, 7/23, 7/24",
    article := article }

/-- The conditions of čl. 52 st. 1: grade I to V ('od I. do V. razreda'), a failing grade in exactly one subject ('iz
najviše jednog nastavnog predmeta imaju ocjenu nedovoljan (1)'). -/
def moveUpScope (p : Pupil) : Prop := 1 ≤ p.grade ∧ p.grade ≤ 5 ∧ 1 ≤ p.failing ∧ p.failing ≤ 1

instance (p : Pupil) : Decidable (moveUpScope p) := by unfold moveUpScope; infer_instance

/-- The conditions of čl. 53 st. 1: grade V to IX ('V. do IX. razreda'), one or two failing grades ('ocjenu nedovoljan
(1) iz najviše dva nastavna predmeta'). -/
def remedialScope (p : Pupil) : Prop := 5 ≤ p.grade ∧ p.grade ≤ 9 ∧ 1 ≤ p.failing ∧ p.failing ≤ 2

instance (p : Pupil) : Decidable (remedialScope p) := by unfold remedialScope; infer_instance

/-- čl. 52 st. 2: 'Učenik ne može prijeći u viši razred ako ima ocjenu nedovoljan (1) iz istog predmeta, kao u
prethodnoj godini'. -/
def sameSubject : Exception Pupil :=
  { source := zpSource "čl. 52 st. 2"
    holds := fun p => p.sameSubjectAsLastYear = true }

/-- čl. 52 st. 1, 3: 'Izuzetno od odredbe članka 50. ovoga Zakona, u viši razred mogu prijeći i učenici od I. do V.
razreda koji na kraju nastavne godine iz najviše jednog nastavnog predmeta imaju ocjenu nedovoljan (1).'; the teachers'
council decides on the class teacher's proposal.

Conditions encoded: grade I to V; exactly one failing grade. Exception: the same subject failed the year before
(st. 2). Allowed: moving up with the failing grade. -/
def moveUp : Norm Pupil Bool :=
  { ({ source := zpSource "čl. 52 st. 1"
       applies := moveUpScope
       allows := fun _ up => up = true } : Permission Pupil Bool).toNorm with
    exceptions := [sameSubject] }

/-- čl. 52 st. 5: 'Učenici od I. do V. razreda s teškoćama u razvoju ne ponavljaju razred, nego prelaze u viši
razred'. -/
def difficulties : Exception Pupil :=
  { source := zpSource "čl. 52 st. 5"
    holds := fun p => p.developmentalDifficulties = true ∧ p.grade ≤ 5 }

/-- čl. 53 st. 1, 2: 'Učenici V. do IX. razreda, koji na kraju nastavne godine imaju ocjenu nedovoljan (1) iz najviše
dva nastavna predmeta, upućuju se na popravni ispit.'; 'Učenici koji ne pristupe polaganju popravnog ispita ili ne
polože popravni ispit, ponavljaju razred.'

Conditions encoded: grade V to IX; one or two failing grades. Exception: čl. 52 st. 5. Compliant: the pupil does not
move up with the failing grade standing (sits the remedial exam; repeats unless it is passed). -/
def remedial : Norm Pupil Bool :=
  { (({ source := zpSource "čl. 53 st. 1"
        applies := remedialScope
        compliant := fun _ up => up = false } : Duty Pupil Bool).toNorm) with
    exceptions := [difficulties] }

/-- Witness: a fifth-grader whose only failing grade at the end of the teaching year is in mathematics, passed the
year before, with no developmental difficulties. -/
def witness : Pupil :=
  { grade := 5, failing := 1, sameSubjectAsLastYear := false, developmentalDifficulties := false }

theorem moveUp_applies : moveUp.applies witness := by
  refine ⟨(by decide : moveUpScope witness), ?_⟩
  intro e he
  simp only [moveUp, List.mem_singleton] at he
  subst he
  simp [sameSubject, witness]

theorem remedial_applies : remedial.applies witness := by
  refine ⟨(by decide : remedialScope witness), ?_⟩
  intro e he
  simp only [remedial, List.mem_singleton] at he
  subst he
  simp [difficulties, witness]

/-- A third-grader with one failing grade: only čl. 52 st. 1 reaches it. -/
def thirdGrader : Pupil := { witness with grade := 3 }

/-- A seventh-grader with one failing grade: only čl. 53 st. 1 reaches it. -/
def seventhGrader : Pupil := { witness with grade := 7 }

/-- In the witness both articles govern: grade V with one failing grade is within 'od I. do V. razreda … iz najviše
jednog' and within 'V. do IX. razreda … iz najviše dva'. The teachers' council may let the pupil move up with the
failing grade (čl. 52 st. 1, 3, 4); čl. 53 sends the pupil to the remedial exam in August and makes the pupil repeat the
fifth grade unless it is passed. The permission allows what the duty forbids. One act, no express clause between them,
and the conditions cross, so specialis does not decide: genuine. -/
theorem conflict : GenuineConflict moveUp remedial :=
  ⟨witness, ⟨moveUp_applies, remedial_applies, ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := thirdGrader) (by decide : moveUpScope thirdGrader)
        (by decide : ¬ remedialScope thirdGrader))
      (not_moreSpecific_of (t := seventhGrader) (by decide : remedialScope seventhGrader)
        (by decide : ¬ moveUpScope seventhGrader))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: a fifth-grader who failed the same subject the year before cannot move up (čl. 52 st. 2); the
permission does not govern. -/
theorem no_collision_same_subject :
    ¬ Collide moveUp remedial { witness with sameSubjectAsLastYear := true } := by
  intro ⟨⟨_, hall⟩, _⟩
  exact hall sameSubject (List.mem_singleton.mpr rfl) rfl

/-- Control: a fourth-grader with one failing grade is outside čl. 53; no collision. -/
theorem no_collision_fourth_grade :
    ¬ Collide moveUp remedial { witness with grade := 4 } := by
  intro ⟨_, ⟨h, _⟩, _⟩
  exact (by decide : ¬ remedialScope { witness with grade := 4 }) h

/-- Control: a fifth-grader with two failing grades is outside čl. 52 st. 1; no collision. -/
theorem no_collision_two_failing :
    ¬ Collide moveUp remedial { witness with failing := 2 } := by
  intro ⟨⟨h, _⟩, _⟩
  exact (by decide : ¬ moveUpScope { witness with failing := 2 }) h

end BihLaw.Findings.Bih0554
