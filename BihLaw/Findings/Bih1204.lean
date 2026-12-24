import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1204: professional examination of educators in Kanton Sarajevo: at the end of an internship of six months to a year (Zakon o predškolskom odgoju i obrazovanju čl. 38 st. 2) vs after one year and before the end of the second year of direct educational work (state Okvirni zakon o predškolskom odgoju i obrazovanju čl. 31 st. 1)

Formalized in MH-960, the shape and the reading of the certified BIH-0288 (Unsko-sanski kanton).

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 31 st. 1:
'Odgajatelji, stručni saradnici i saradnici koji prvi put zasnivaju radni odnos u predškolskoj ustanovi, obavezni su nakon
jedne godine, a prije isteka druge godine neposrednog odgojno-obrazovnog rada, položiti stručni ispit.' st. 2: 'Nadležne
obrazovne vlasti će pitanje polaganja stručnih ispita regulirati posebnim propisom.' čl. 3 binds the cantons' education
authorities and the registered institutions; čl. 51: cantonal laws to be aligned within six months; čl. 53 st. 2: private
institutions too.

Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo (Službene novine Kantona Sarajevo 26/08, 21/09, 33/21, 31/22;
no amendment touched the article), čl. 38 st. 1: 'Odgajatelji i druga stručna lica koja prvi put zasnivaju radni odnos u
predškolskoj ustanovi imaju status pripravnika.' st. 2: 'Pripravnički rad u predškolskoj ustanovi traje najmanje šest
mjeseci, a najviše jednu godinu, i po završetku pripravničkog staža pripravnik je obavezan položiti stručni ispit.' st. 3:
the institution issues 'rješenje o pripravničkom stažu sa rokom polaganja stručnog ispita'; st. 4: an intern who does not
pass within that period loses the internship there; st. 7: the minister regulates the examination.

Modelling choices.
* Situation: a person first employed in a preschool institution of the canton as an educator or other expert staff, the
  length of her internship in whole months and the examination deadline (both in the institution's decision, st. 3), and
  months of direct educational work done before this employment.
* 'Druga stručna lica' is wider in its words than the framework's 'stručni saradnici i saradnici'; the situation is limited
  to staff under both. The witness is an educator, whom both articles name.
* Conduct: when she passes the examination, as the number of whole months since her employment began (`none`: she does not
  pass). She works directly with the children from the first day without interruption (under a mentor), so the months of
  her employment are months of direct educational work.
* KS st. 2 with st. 3 is read as allowing the examination from the end of the internship to the deadline the decision
  fixes; st. 4 makes passing by then a condition of staying. The act sets no bound on that deadline; the witness's decision
  fixes the eighth month.
* **The reading of 'nakon jedne godine, a prije isteka druge godine' decides it** (`Reading`), as in BIH-0288 and BIH-0348:
  the period in which the examination is passed (`.window`); 'nakon jedne godine' says something only if passing earlier is
  outside the duty. On the other reading (`.deadlineOnly`) passing earlier honours the framework and there is no collision
  (`no_collision_deadlineOnly`).
* Prior direct educational work can remove the collision (`no_collision_with_prior_work`); so can an internship of a full
  year (`no_collision_full_year`): the clash comes from the shorter internships the cantonal law allows.
* Framework čl. 31 st. 2 leaves 'pitanje polaganja stručnih ispita' to a special regulation of the authorities. It does not
  say that the regulation may depart from the time st. 1 itself sets, so it is not encoded as a `yields` clause.
* Binding force: framework čl. 3, čl. 51. No provision in corpus ranks the framework law above cantonal law; whether the
  State could bind the cantons in preschool education is a constitutional question this module does not decide. No clause of
  either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1204

/-- A person first employed in a preschool institution of Kanton Sarajevo. -/
structure Person where
  /-- She is employed as an educator or as other expert staff that the framework law calls stručni saradnik or saradnik. -/
  educatorOrAssociate : Bool
  /-- This is her first employment in a preschool institution. -/
  firstEmploymentInPreschool : Bool
  /-- The length of her internship in whole months, as the institution's decision fixes it (KS čl. 38 st. 3). -/
  internshipMonths : Nat
  /-- The deadline for the examination in the institution's decision, in whole months from the employment (st. 3). -/
  examDeadlineMonth : Nat
  /-- Months of direct educational work done before this employment. -/
  priorDirectMonths : Nat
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

def ksSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 26/08, 21/09, 33/21, 31/22",
    article := article }

/-- Framework čl. 31 st. 1: 'Odgajatelji, stručni saradnici i saradnici koji prvi put zasnivaju radni odnos u
predškolskoj ustanovi, obavezni su nakon jedne godine, a prije isteka druge godine neposrednog odgojno-obrazovnog rada,
položiti stručni ispit.'

Conditions encoded: an educator, stručni saradnik or saradnik in her first employment in a preschool institution.
Compliant: she passes when her months of direct educational work are, on `.window`, at least 12 and fewer than 24;
on `.deadlineOnly`, fewer than 24. -/
def frameworkExam (r : Reading) : Norm Person (Option Nat) :=
  ({ source := frameworkSource "čl. 31 st. 1"
     applies := fun p => p.educatorOrAssociate = true ∧ p.firstEmploymentInPreschool = true
     compliant := fun p c => ∃ m, c = some m ∧ (r = .window → 12 ≤ p.priorDirectMonths + m) ∧
       p.priorDirectMonths + m < 24 } : Duty Person (Option Nat)).toNorm

/-- KS čl. 38 st. 2 with st. 1: 'Odgajatelji i druga stručna lica koja prvi put zasnivaju radni odnos u predškolskoj
ustanovi imaju status pripravnika.' 'Pripravnički rad u predškolskoj ustanovi traje najmanje šest mjeseci, a najviše jednu
godinu, i po završetku pripravničkog staža pripravnik je obavezan položiti stručni ispit.'

Conditions encoded: an educator or other expert staff in her first employment in a preschool institution (an intern), with
an internship of six to twelve months. Allowed: passing in any month from the end of the internship to the deadline of the
decision (st. 3: 'rješenje o pripravničkom stažu sa rokom polaganja stručnog ispita'). -/
def ksExam : Norm Person (Option Nat) :=
  ({ source := ksSource "čl. 38 st. 2"
     applies := fun p => p.educatorOrAssociate = true ∧ p.firstEmploymentInPreschool = true ∧
       6 ≤ p.internshipMonths ∧ p.internshipMonths ≤ 12
     allows := fun p c => ∃ m, c = some m ∧ p.internshipMonths ≤ m ∧ m ≤ p.examDeadlineMonth } : Permission Person (Option Nat)).toNorm

/-- Witness: on 1 September 2026 a kindergarten in Sarajevo employs a newly graduated educator, her first employment
in a preschool institution; its decision fixes a six-month internship and the eighth month as the deadline for the
examination. She has done no direct educational work before.
In the seventh month (March 2027), after the internship, she passes the examination. -/
def witness : Person :=
  { educatorOrAssociate := true, firstEmploymentInPreschool := true, internshipMonths := 6, examDeadlineMonth := 8,
    priorDirectMonths := 0 }

/-- On the window reading both norms govern the witness: she is an educator in her first preschool employment, an
intern with a six-month internship. The cantonal law allows (indeed requires) her to pass once the internship ends, so
passing in month seven is lawful under it; the framework law requires a year of direct educational work first, so
passing in month seven does not honour it. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict (frameworkExam .window) ksExam :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, by decide⟩,
    some 7, ⟨7, rfl, by decide, by decide⟩, fun ⟨m, hc, h1, _⟩ => by
      cases hc
      have := h1 rfl
      simp [witness] at this⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the deadline-only reading, every month the cantonal law allows the witness (the seventh and eighth) is before the
end of the second year and honours the framework too. -/
theorem no_collision_deadlineOnly : ¬ Collide (frameworkExam .deadlineOnly) ksExam witness := by
  intro ⟨_, _, c, ⟨m, hc, h1, h2⟩, h⟩
  subst hc
  exact h ⟨m, rfl, fun h => Reading.noConfusion h, by simp only [witness] at h1 h2 ⊢; omega⟩

/-- Control: with six months of direct educational work before (e.g. as a volunteer), every month the
decision allows honours both, also on the window reading. -/
theorem no_collision_with_prior_work :
    ¬ Collide (frameworkExam .window) ksExam { witness with priorDirectMonths := 6 } := by
  intro ⟨_, _, c, ⟨m, hc, h1, h2⟩, h⟩
  subst hc
  exact h ⟨m, rfl, fun _ => by simp only [witness] at h1 h2 ⊢; omega, by simp only [witness] at h1 h2 ⊢; omega⟩

/-- Control: a full-year internship with the examination due by the fourteenth month honours both, also on the window
reading: the clash comes from the shorter internships the cantonal law allows. -/
theorem no_collision_full_year :
    ¬ Collide (frameworkExam .window) ksExam { witness with internshipMonths := 12, examDeadlineMonth := 14 } := by
  intro ⟨_, _, c, ⟨m, hc, h1, h2⟩, h⟩
  subst hc
  exact h ⟨m, rfl, fun _ => by simp only [witness] at h1 h2 ⊢; omega, by simp only [witness] at h1 h2 ⊢; omega⟩

end BihLaw.Findings.Bih1204
