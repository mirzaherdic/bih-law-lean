import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0288: professional examination of staff first employed in a preschool institution: after one year and before the end of the second year of direct educational work (state Okvirni zakon čl. 31 st. 1) vs at the end of an internship of six months to one year (USK Zakon o predškolskom odgoju i obrazovanju čl. 50 st. 2)

Formalized in MH-635, the shape and the reading of the certified BIH-0348 (Republika Srpska).

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 31 (title
'Polaganje stručnog ispita') st. 1: 'Odgajatelji, stručni saradnici i saradnici koji prvi put zasnivaju radni odnos u
predškolskoj ustanovi, obavezni su nakon jedne godine, a prije isteka druge godine neposrednog odgojno-obrazovnog rada,
položiti stručni ispit.' st. 2: 'Nadležne obrazovne vlasti će pitanje polaganja stručnih ispita regulirati posebnim
propisom.' čl. 3 binds the cantons' education authorities and the registered institutions ('obavezni su primjenjivati i
poštivati principe i norme utvrđene ovim zakonom'); čl. 51: cantonal laws to be aligned within six months; čl. 53 st. 2:
private institutions too.

Zakon o predškolskom odgoju i obrazovanju (Službeni glasnik Unsko-sanskog kantona 5/26), čl. 50 (title 'Polaganje
stručnog ispita') st. 1: 'Odgajatelji, stručni saradnici i saradnici koji prvi put zasnivaju radni odnos u predškolskoj
ustanovi imaju status pripravnika.' st. 2: 'Pripravnički staž traje najmanje šest mjeseci, a najviše jednu godinu, a po
završetku pripravničkog staža, pripravnik je obavezan položiti stručni ispit.' st. 4: the institution issues 'rješenje o
pripravničkom stažu sa rokom polaganja stručnog ispita'; st. 5: an intern who does not pass within that period loses the
job; st. 6: the minister regulates the examination.

Modelling choices.
* Situation: a person first employed in a preschool institution of the canton as an educator, stručni saradnik or
  saradnik, the length of her internship in whole months (fixed by the institution's decision, st. 4), and months of
  direct educational work done before this employment.
* Conduct: when she passes the examination, as the number of whole months since her employment began (`none`: she
  does not pass). She works directly with the children from the first day without interruption (an intern works under a
  mentor, but with the children), so the months of her employment are months of direct educational work.
* USK st. 2 with st. 4 is read as allowing the examination from the end of the internship ('po završetku pripravničkog
  staža, pripravnik je obavezan položiti stručni ispit') to the deadline the decision fixes (st. 4); st. 5 makes passing
  by then a condition of keeping the job. The act sets no bound on that deadline; the witness's decision fixes the
  eighth month.
* **The reading of 'nakon jedne godine, a prije isteka druge godine' decides it** (`Reading`), as in BIH-0348: the
  period in which the examination is passed, after a year of direct educational work (`.window`); 'nakon jedne godine'
  says something only if passing earlier is outside the duty. On the other reading (`.deadlineOnly`) passing earlier
  honours the framework and there is no collision (`no_collision_deadlineOnly`).
* Prior direct educational work would shift the framework period and can remove the collision
  (`no_collision_with_prior_work`); so can an internship of a full year (`no_collision_full_year`): the clash comes from
  the shorter internships the cantonal law allows.
* Binding force: framework čl. 3, čl. 51. No provision in corpus ranks the framework law above cantonal law; whether
  the State could bind the cantons in preschool education is a constitutional question this module does not decide. No
  clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0288

/-- A person first employed in a preschool institution of Unsko-sanski kanton. -/
structure Person where
  /-- She is employed as an educator, a stručni saradnik or a saradnik. -/
  educatorOrAssociate : Bool
  /-- This is her first employment in a preschool institution. -/
  firstEmploymentInPreschool : Bool
  /-- The length of her internship in whole months, as the institution's decision fixes it (USK čl. 50 st. 4). -/
  internshipMonths : Nat
  /-- The deadline for the examination in the institution's decision, in whole months from the employment (st. 4). -/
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

def uskSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 5/26",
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

/-- USK čl. 50 st. 2 with st. 1: 'Odgajatelji, stručni saradnici i saradnici koji prvi put zasnivaju radni odnos u
predškolskoj ustanovi imaju status pripravnika.' 'Pripravnički staž traje najmanje šest mjeseci, a najviše jednu godinu,
a po završetku pripravničkog staža, pripravnik je obavezan položiti stručni ispit.'

Conditions encoded: an educator, stručni saradnik or saradnik in her first employment in a preschool institution (an
intern), with an internship of six to twelve months. Allowed: passing in any month from the end of the internship to
the deadline of the decision (st. 4: 'rješenje o pripravničkom stažu sa rokom polaganja stručnog ispita'). -/
def uskExam : Norm Person (Option Nat) :=
  ({ source := uskSource "čl. 50 st. 2"
     applies := fun p => p.educatorOrAssociate = true ∧ p.firstEmploymentInPreschool = true ∧
       6 ≤ p.internshipMonths ∧ p.internshipMonths ≤ 12
     allows := fun p c => ∃ m, c = some m ∧ p.internshipMonths ≤ m ∧ m ≤ p.examDeadlineMonth } : Permission Person (Option Nat)).toNorm

/-- Witness: on 1 September 2026 a public kindergarten in Bihać employs a newly graduated educator, her first employment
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
theorem conflict : GenuineConflict (frameworkExam .window) uskExam :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, by decide⟩,
    some 7, ⟨7, rfl, by decide, by decide⟩, fun ⟨m, hc, h1, _⟩ => by
      cases hc
      have := h1 rfl
      simp [witness] at this⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the deadline-only reading, every month the cantonal law allows the witness (the seventh and eighth) is before the
end of the second year and honours the framework too. -/
theorem no_collision_deadlineOnly : ¬ Collide (frameworkExam .deadlineOnly) uskExam witness := by
  intro ⟨_, _, c, ⟨m, hc, h1, h2⟩, h⟩
  subst hc
  exact h ⟨m, rfl, fun h => Reading.noConfusion h, by simp only [witness] at h1 h2 ⊢; omega⟩

/-- Control: with six months of direct educational work before (e.g. a volunteer traineeship, st. 3), every month the
decision allows honours both, also on the window reading. -/
theorem no_collision_with_prior_work :
    ¬ Collide (frameworkExam .window) uskExam { witness with priorDirectMonths := 6 } := by
  intro ⟨_, _, c, ⟨m, hc, h1, h2⟩, h⟩
  subst hc
  exact h ⟨m, rfl, fun _ => by simp only [witness] at h1 h2 ⊢; omega, by simp only [witness] at h1 h2 ⊢; omega⟩

/-- Control: a full-year internship with the examination due by the fourteenth month honours both, also on the window
reading: the clash comes from the shorter internships the cantonal law allows. -/
theorem no_collision_full_year :
    ¬ Collide (frameworkExam .window) uskExam { witness with internshipMonths := 12, examDeadlineMonth := 14 } := by
  intro ⟨_, _, c, ⟨m, hc, h1, h2⟩, h⟩
  subst hc
  exact h ⟨m, rfl, fun _ => by simp only [witness] at h1 h2 ⊢; omega, by simp only [witness] at h1 h2 ⊢; omega⟩

end BihLaw.Findings.Bih0288
