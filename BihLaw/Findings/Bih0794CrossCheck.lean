import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0794, cross-check (MH-1139)

Second formalization, written without reading `BihLaw.Findings.Bih0794` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1139 and the text in
`corpus/canton-zapadnohercegovacki/zakon-o-visokom-obrazovanju/` (Narodne novine Županije Zapadnohercegovačke 10/09).

**The texts.**

* Čl. 135 st. 6 (st. 2 says the same): "Studijskim programom utvrđuje se odnos bodova stečenih u predispitnim obvezama i
  na ispitu, s tim da predispitne obveze ne mogu iznositi manje od 30 ni više od 70 bodova."
* Čl. 135 st. 7: "Svaki predmet ukupno nosi 100 obrazovnih bodova, koje student kroz aktivnost tijekom nastave ostvaruje
  70, a na završnom ispitu 30 obrazovnih bodova …"
* Čl. 135 st. 9: "… na obvezni završni ispit izlazi student koji je tijekom nastave ostvario od 40.0 do 70.0 %."
* Čl. 160: "Odredbe ovog Zakona ne odnose se na teološke fakultete, visoke teološke škole i teološke akademije."

**Readings.**

* 'Predispitne obveze' and 'aktivnost tijekom nastave' are one part of the mark, 'ispit' and 'završni ispit' the other:
  st. 1 and 5 know only the points followed during teaching, and st. 9 lets the student sit the final exam on the points
  earned during teaching.
* St. 6 leaves the ratio to the study programme, within bounds: a permission to set any split of the 100 points with 30
  to 70 before the exam. St. 7 fixes the split of "svaki predmet". Its figures are the most a student can earn in each part
  (they add up to the 100), not what each student must reach; st. 9 confirms it (from 40 to 70).
* As bare bounds st. 6 could be kept together with st. 7 (`bounds_alone_compatible`); the collision is with the choice.
* Neither paragraph gives way to the other ('izuzetno', 'ako studijskim programom nije drugačije određeno'), and both
  cover every subject of a study programme.

**The witness.** A study programme gives a subject 50 points for pre-exam obligations and 50 for the exam.
-/

namespace BihLaw.Findings.Bih0794CrossCheck

open BihLaw

/-- A subject whose 100 points are to be split. -/
structure Situation where
  /-- a subject of a study programme ("Studijskim programom", "Svaki predmet") -/
  subjectOfProgramme : Bool
  /-- at a theological faculty, school or academy (čl. 160) -/
  theological : Bool
  deriving DecidableEq, Repr

/-- The split applied to the subject, in points. -/
structure Split where
  /-- 'predispitne obveze' / 'aktivnost tijekom nastave' -/
  beforeExam : Nat
  /-- 'ispit' / 'završni ispit' -/
  finalExam : Nat
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o visokom obrazovanju"
    gazette := "Narodne novine Županije Zapadnohercegovačke 10/09", article }

/-- Čl. 160: "Odredbe ovog Zakona ne odnose se na teološke fakultete, visoke teološke škole i teološke akademije." -/
def theologicalOut : Exception Situation where
  source := src "čl. 160"
  holds s := s.theological = true

/-- The splits st. 6 leaves to the study programme, of the 100 points a subject carries (st. 7). -/
def WithinBounds (c : Split) : Prop :=
  c.beforeExam + c.finalExam = 100 ∧ 30 ≤ c.beforeExam ∧ c.beforeExam ≤ 70

/-- Čl. 135 st. 6 (and st. 2): "Studijskim programom utvrđuje se odnos bodova stečenih u predispitnim obvezama i na
ispitu, s tim da predispitne obveze ne mogu iznositi manje od 30 ni više od 70 bodova." -/
def programmeSetsSplit : Norm Situation Split where
  source := src "čl. 135 st. 6"
  enacted := 20090714
  scope s := s.subjectOfProgramme = true
  exceptions := [theologicalOut]
  deontic := .permission fun _ c => WithinBounds c

/-- Čl. 135 st. 7: "Svaki predmet ukupno nosi 100 obrazovnih bodova, koje student kroz aktivnost tijekom nastave
ostvaruje 70, a na završnom ispitu 30 obrazovnih bodova". -/
def fixedSplit : Norm Situation Split where
  source := src "čl. 135 st. 7"
  enacted := 20090714
  scope s := s.subjectOfProgramme = true
  exceptions := [theologicalOut]
  deontic := .duty fun _ c => c.beforeExam = 70 ∧ c.finalExam = 30

def witness : Situation := { subjectOfProgramme := true, theological := false }

/-- A study programme may set 50 points before the exam and 50 on it under st. 6; st. 7 gives every subject 70 and 30.
One act, the same conditions, no clause on priority: neither paragraph is settled over the other. -/
theorem conflict : GenuineConflict programmeSetsSplit fixedSplit := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · exact ⟨rfl, by simp [programmeSetsSplit, theologicalOut, witness]⟩
  · exact ⟨rfl, by simp [fixedSplit, theologicalOut, witness]⟩
  · exact ⟨⟨50, 50⟩, by simp [WithinBounds], by simp⟩

/-- Control: the bounds of st. 6 alone, without the choice it gives, can be kept together with st. 7. -/
theorem bounds_alone_compatible : WithinBounds ⟨70, 30⟩ := by simp [WithinBounds]

end BihLaw.Findings.Bih0794CrossCheck
