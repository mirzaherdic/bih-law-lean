import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0832: the term of the student member of the governing board of a public university: four years for the members the senate appoints (Okvirni zakon o visokom obrazovanju čl. 15 st. 2) vs one year for the student representative (Kanton Sarajevo Zakon o visokom obrazovanju čl. 58 st. 2, 10)

Formalized in MH-815, in the shape of the certified BIH-0322 (Republika Srpska, the same words).

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09):
* čl. 14 st. 1: 'Odgovornost za poslovanje licencirane javne visokoškolske ustanove nosi upravni odbor univerziteta ili
  visoke škole (u daljnjem tekstu: upravni odbor).'
* čl. 15 st. 1: between seven and eleven members, 'od kojih najmanje jednu trećinu imenuje osnivač, a ostale imenuje senat
  te visokoškolske ustanove u skladu sa statutom'. St. 2: 'Senat univerziteta imenuje i razrješava članove upravnog odbora
  na mandat od četiri godine, u javnoj i transparentnoj proceduri javnog konkursa.'

Zakon o visokom obrazovanju (Službene novine Kantona Sarajevo 36/22, 28/25; 28/25 did not change čl. 58):
* čl. 58 st. 2: 'Upravni odbor javne visokoškolske ustanove kao univerziteta ima 11 članova – četiri imenuje osnivač, a
  ostale članove imenuje senat univerziteta od kojih je jedan predstavnik redovnih studenta.'
* st. 10: 'Članovi upravnog odbora imenuju se na period od četiri godine, sa mogućnošću još jednog izbora, osim
  predstavnika studenata čiji mandat traje godinu dana.'

Modelling choices.
* Situation: a member of the governing board of a higher education institution in Kanton Sarajevo is being appointed:
  `licensed`, `isPublic`, `university` (framework čl. 14 st. 1, čl. 15 st. 2 'Senat univerziteta'), `bySenate` and
  `student` (KS čl. 58 st. 10 'predstavnika studenata').
* Conduct: the term, in years, the appointment gives.
* The framework (`Reading`): 'na mandat od četiri godine' fixes the term of every member the senate appoints (`.fixed`, on
  which the theorem rests; KS st. 10 uses like words, 'na period od četiri godine', for a fixed term). Read as a maximum
  (`.ceiling`), one year meets both and nothing collides (`no_collision_ceiling`). The framework has no student seat, but
  excepts no group from st. 2.
* The loss of student status before the term ends is a separate matter of dismissal, not a term.
* Only the term is formalized; the procedure of choosing the student is not claimed here.
* Theological institutions (framework čl. 65 st. 1) are not public universities: outside the case.
* Binding force: framework čl. 63 st. 1. Whether the State could bind the cantons in higher education is a constitutional
  question this module does not decide. No clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0832

/-- A member of the governing board of a higher education institution in Kanton Sarajevo being appointed. -/
structure Appointment where
  /-- The institution is licensed ('licencirane', framework čl. 14 st. 1). -/
  licensed : Bool
  /-- The institution is public ('javne', framework čl. 14 st. 1). -/
  isPublic : Bool
  /-- The institution is a university ('Senat univerziteta', framework čl. 15 st. 2). -/
  university : Bool
  /-- The senate appoints the member. -/
  bySenate : Bool
  /-- The member is the representative of students (KS čl. 58 st. 2, 10). -/
  student : Bool
  deriving Repr

/-- How 'na mandat od četiri godine' in framework čl. 15 st. 2 is read. -/
inductive Reading where
  /-- The term is four years. -/
  | fixed
  /-- The term is at most four years. -/
  | ceiling
  deriving Repr, DecidableEq

/-- The terms the reading admits. -/
def Reading.admits : Reading → Nat → Prop
  | .fixed, years => years = 4
  | .ceiling, years => years ≤ 4

/-- Framework čl. 15 st. 2 with čl. 14 st. 1.

Conditions encoded: a member of the board of a licensed public university, appointed by its senate. Compliant: a term the
reading admits. -/
def framework (r : Reading) : Norm Appointment Nat :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 59/07, 59/09",
        article := "čl. 15 st. 2" }
    scope := fun s => s.licensed = true ∧ s.isPublic = true ∧ s.university = true ∧ s.bySenate = true
    deontic := .duty fun _ years => r.admits years }

def ksSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25",
    article := article }

/-- KS čl. 58 st. 10: '… osim predstavnika studenata čiji mandat traje godinu dana.'

Conditions encoded: a board member who represents students. Compliant: a term of one year. -/
def ksStudent : Norm Appointment Nat :=
  (fixes (ksSource "čl. 58 st. 10") (fun s => s.student = true) 1).toNorm

/-- KS čl. 58 st. 10 for the others: 'imenuju se na period od četiri godine'. -/
def ksOthers : Norm Appointment Nat :=
  (fixes (ksSource "čl. 58 st. 10") (fun s => s.student = false) 4).toNorm

/-- Witness: the senate of a licensed public university in Kanton Sarajevo appoints the representative of regular students
to the governing board (KS čl. 58 st. 2). -/
def witness : Appointment :=
  { licensed := true, isPublic := true, university := true, bySenate := true, student := true }

/-- In the witness both norms govern: the framework gives every member the senate appoints four years, the KS law the
student member one. The appointment states one term: no conduct honours both. Different legal orders and no deferring
clause: genuine. -/
theorem conflict : GenuineConflict (framework .fixed) ksStudent :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨h1, h2⟩ => absurd (h1.symm.trans h2) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the `.ceiling` reading a term of one year meets both in every situation. -/
theorem no_collision_ceiling (s : Appointment) : ¬ Collide (framework .ceiling) ksStudent s :=
  fun ⟨_, _, h⟩ => h 1 ⟨show 1 ≤ 4 by decide, rfl⟩

/-- Control: the other members the senate appoints have four years under both laws. -/
theorem no_collision_others (s : Appointment) : ¬ Collide (framework .fixed) ksOthers s :=
  fun ⟨_, _, h⟩ => h 4 ⟨rfl, rfl⟩

end BihLaw.Findings.Bih0832
