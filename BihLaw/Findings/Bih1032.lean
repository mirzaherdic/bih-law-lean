import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1032: professional examination of staff first employed in a preschool institution: after nine months and before the end of the second year of direct educational work (Bosansko-podrinjski kanton Goražde, Zakon o predškolskom odgoju i obrazovanju čl. 49 st. 1, as replaced by 7/14) vs after one year and before the end of the second year (state Okvirni zakon čl. 31 st. 1)

Formalized in MH-914, the shape and the reading of the certified BIH-0288 (Unsko-sanski kanton) and BIH-0348 (Republika
Srpska).

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 31 st. 1:
'Odgajatelji, stručni saradnici i saradnici koji prvi put zasnivaju radni odnos u predškolskoj ustanovi, obavezni su
nakon jedne godine, a prije isteka druge godine neposrednog odgojno-obrazovnog rada, položiti stručni ispit.' st. 2:
'Nadležne obrazovne vlasti će pitanje polaganja stručnih ispita regulirati posebnim propisom.' čl. 3 binds the cantons'
education authorities and the registered institutions; čl. 51: cantonal laws to be aligned within six months.

Zakon o predškolskom odgoju i obrazovanju Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog
kantona Goražde 15/09, 7/14; 7/14 applied by hand in MH-759), čl. 49 st. 1 (replaced by 7/14 čl. 4): 'Odgajatelji,
stručni saradnici i saradnici koji prvi put zasnivaju radni odnos u predškolskoj ustanovi, obvezni su nakon devet mjeseci,
a prije isteka druge godine neposrednog odgojno-obrazovnog rada, položiti stručni ispit.' st. 2: who does not pass 'u roku
iz stava 1.' loses the job.

Modelling choices.
* Situation: a person employed in a preschool institution of the canton. Conduct: when she passes the examination, as the
  whole months of direct educational work she has completed by then (`none`: she does not pass). Both articles count
  'neposrednog odgojno-obrazovnog rada', so earlier work counts alike under both and needs no field.
* **The reading decides it** (`Reading`), as in BIH-0288: the two times bound the period in which the examination is
  passed (`.window`); 'nakon jedne godine' says something only if passing earlier is outside the duty. On the other
  reading (`.deadlineOnly`) passing earlier honours the framework and there is no collision
  (`no_collision_deadlineOnly`).
* The cantonal paragraph is worded as a duty. The duty to pass within a period leaves the choice of the time in it to
  the candidate, and that is the permission encoded: any time from nine months to before the end of the second year. As
  duties the two do not clash: passing in the second year honours both (`duties_meetable`). The finding is therefore a
  permission conflict: what the canton lets her do in months nine to twelve the framework does not.
* Binding force: framework čl. 3, čl. 51. No provision in corpus ranks the framework law above cantonal law; whether the
  State could bind the cantons in preschool education is a constitutional question this module does not decide. St. 2
  leaves the regulation of the examination to the cantons, but st. 1 itself fixes the time. No clause of either act orders
  the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1032

/-- A person employed in a preschool institution of Bosansko-podrinjski kanton Goražde. -/
structure Person where
  /-- She is employed as an educator, a stručni saradnik or a saradnik. -/
  educatorOrAssociate : Bool
  /-- This is her first employment in a preschool institution. -/
  firstEmploymentInPreschool : Bool
  deriving Repr

/-- The two readings of framework čl. 31 st. 1. -/
inductive Reading where
  /-- The examination is passed after one year and before the end of the second year of direct educational work. -/
  | window
  /-- Only the end is binding: the examination is passed before the end of the second year. -/
  | deadlineOnly
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

def bpkSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 15/09, 7/14",
    article := article }

/-- Framework čl. 31 st. 1: 'Odgajatelji, stručni saradnici i saradnici koji prvi put zasnivaju radni odnos u
predškolskoj ustanovi, obavezni su nakon jedne godine, a prije isteka druge godine neposrednog odgojno-obrazovnog rada,
položiti stručni ispit.'

Conditions encoded: an educator, stručni saradnik or saradnik in her first employment in a preschool institution.
Compliant: she passes with, on `.window`, at least 12 and fewer than 24 months of direct educational work completed; on
`.deadlineOnly`, fewer than 24. -/
def frameworkExam (r : Reading) : Norm Person (Option Nat) :=
  ({ source := frameworkSource "čl. 31 st. 1"
     applies := fun p => p.educatorOrAssociate = true ∧ p.firstEmploymentInPreschool = true
     compliant := fun _ c => ∃ m, c = some m ∧ (r = .window → 12 ≤ m) ∧ m < 24 } : Duty Person (Option Nat)).toNorm

/-- BPK čl. 49 st. 1: '… koji prvi put zasnivaju radni odnos u predškolskoj ustanovi, obvezni su nakon devet mjeseci, a
prije isteka druge godine neposrednog odgojno-obrazovnog rada, položiti stručni ispit.'

Conditions encoded: as in the framework. Allowed: passing at any time from nine months of direct educational work to
before the end of the second year. -/
def bpkExam : Norm Person (Option Nat) :=
  ({ source := bpkSource "čl. 49 st. 1"
     applies := fun p => p.educatorOrAssociate = true ∧ p.firstEmploymentInPreschool = true
     allows := fun _ c => ∃ m, c = some m ∧ 9 ≤ m ∧ m < 24 } : Permission Person (Option Nat)).toNorm

/-- The same paragraph as the duty it is worded as. -/
def bpkExamDuty : Norm Person (Option Nat) :=
  ({ source := bpkSource "čl. 49 st. 1"
     applies := fun p => p.educatorOrAssociate = true ∧ p.firstEmploymentInPreschool = true
     compliant := fun _ c => ∃ m, c = some m ∧ 9 ≤ m ∧ m < 24 } : Duty Person (Option Nat)).toNorm

/-- Witness: on 1 September 2026 the public kindergarten in Goražde employs a newly graduated educator, her first
employment in a preschool institution; she works with the children from the first day. In mid-June 2027, with nine months
of direct educational work completed, she passes the examination. -/
def witness : Person := { educatorOrAssociate := true, firstEmploymentInPreschool := true }

/-- On the window reading both norms govern the witness: the cantonal law lets her pass after nine months, the framework
only after a year of direct educational work. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict (frameworkExam .window) bpkExam :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    some 9, ⟨9, rfl, by decide, by decide⟩, fun ⟨m, hc, h1, _⟩ => by
      cases hc
      exact absurd (h1 rfl) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the deadline-only reading, every time the cantonal law allows honours the framework too. -/
theorem no_collision_deadlineOnly (p : Person) : ¬ Collide (frameworkExam .deadlineOnly) bpkExam p := by
  intro ⟨_, _, c, ⟨m, hc, _, h2⟩, h⟩
  exact h ⟨m, hc, fun h => Reading.noConfusion h, h2⟩

/-- Control: as duties the two never clash, also on the window reading: passing with twelve months completed honours
both. -/
theorem duties_meetable (p : Person) : ¬ Collide (frameworkExam .window) bpkExamDuty p := by
  intro ⟨_, _, h⟩
  exact h (some 12) ⟨⟨12, rfl, fun _ => by decide, by decide⟩, ⟨12, rfl, by decide, by decide⟩⟩

end BihLaw.Findings.Bih1032
