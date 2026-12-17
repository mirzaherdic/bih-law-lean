import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0348: Professional examination of staff first employed in a preschool institution: to be passed after one year and before the end of the second year of direct educational work (state Okvirni zakon čl. 31 st. 1) vs a person with six months' experience outside a preschool institution must pass it within ten months of employment or the employment ends (RS čl. 69 st. 1-2)

Formalized in MH-547.

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 31 (title
'Polaganje stručnog ispita') st. 1: 'Odgajatelji, stručni saradnici i saradnici koji prvi put zasnivaju radni odnos u
predškolskoj ustanovi, obavezni su nakon jedne godine, a prije isteka druge godine neposrednog odgojno-obrazovnog rada,
položiti stručni ispit.' st. 2: 'Nadležne obrazovne vlasti će pitanje polaganja stručnih ispita regulirati posebnim
propisom.' čl. 3 binds the RS education authorities and the registered institutions; čl. 51: harmonisation within six
months; čl. 53 st. 2: private institutions too.

Zakon o predškolskom vaspitanju i obrazovanju (Službeni glasnik Republike Srpske 100/25, 59/26; 59/26 applied by hand:
its čl. 4 put 'šest mjeseci' for 'godinu dana' in čl. 69 st. 1), čl. 69 st. 1: 'Lice sa stečenim visokim obrazovanjem
koje je steklo radni staž ili iskustvo u svojoj struci u trajanju od šest mjeseci van predškolske ustanove, a nije
položilo stručni ispit, može zasnovati radni odnos ukoliko ispunjava uslove propisane ovim zakonom.' st. 2: 'Lice iz
stava 1. ovog člana dužno je položiti stručni ispit u roku od deset mjeseci od dana zasnivanja radnog odnosa u
predškolskoj ustanovi, a u protivnom prestaje mu radni odnos.' st. 3: such a person is not a trainee.

Modelling choices.
* Situation: a person first employed in an RS preschool institution as an educator, stručni saradnik or saradnik: her
  higher education, months of experience in her profession outside preschool institutions, whether she has passed the
  examination, and months of direct educational work done before this employment.
* Conduct: when she passes the examination, as the number of whole months since her employment began (`none`: she
  does not pass). She works directly with the children from the first day without interruption, so the months of her
  employment are months of direct educational work; work before it is counted separately (`priorDirectMonths`).
* **The reading of 'nakon jedne godine, a prije isteka druge godine' decides it** (`Reading`). This module reads it as
  the period in which the examination is passed, after a year of direct educational work (`.window`): the act names
  both ends, and 'nakon jedne godine' says something only if passing earlier is outside the duty; a year of practice
  before the examination is its evident point. Brčko čl. 28 st. 1 copies the words, and its st. 2 ends the employment
  only for not passing 'u roku od dvije godine'; that sanction leaves the opening of the period as it is. On the other
  reading (`.deadlineOnly`), 'nakon jedne godine' only says when the duty falls due, passing earlier honours it, and
  there is no collision (`no_collision_deadlineOnly`).
* RS 'u roku od deset mjeseci' is taken as up to and including ten whole months (`m ≤ 10`), the reading most
  favourable to joint compliance; the framework's 'nakon jedne godine' as at least twelve whole months of direct
  educational work, and 'prije isteka druge godine' as fewer than twenty-four.
* Experience outside a preschool institution that is not educational work (a psychologist in a health centre) is not
  'neposredni odgojno-obrazovni rad'; prior direct educational work would shift the framework period and can remove
  the collision (`no_collision_with_prior_work`).
* Binding force: framework čl. 3, čl. 51. No provision in corpus ranks the framework law above entity law; whether the
  State could bind the entities in preschool education is a constitutional question this module does not decide. No
  clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0348

/-- A person first employed in an RS preschool institution. -/
structure Person where
  /-- She is employed as an educator, a stručni saradnik or a saradnik. -/
  educatorOrAssociate : Bool
  /-- This is her first employment in a preschool institution. -/
  firstEmploymentInPreschool : Bool
  /-- She has higher education ('stečeno visoko obrazovanje'). -/
  higherEducation : Bool
  /-- Months of service or experience in her profession outside preschool institutions. -/
  experienceOutsideMonths : Nat
  /-- She has already passed the professional examination. -/
  examPassed : Bool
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

def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o predškolskom vaspitanju i obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 100/25, 59/26",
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

/-- RS čl. 69 st. 2 with st. 1: 'Lice iz stava 1. ovog člana dužno je položiti stručni ispit u roku od deset mjeseci
od dana zasnivanja radnog odnosa u predškolskoj ustanovi …'.

Conditions encoded: higher education; at least six months of service or experience in her profession outside
preschool institutions; the examination not passed. Compliant: she passes within ten months of her employment. -/
def rsExam : Norm Person (Option Nat) :=
  ({ source := rsSource "čl. 69 st. 2"
     applies := fun p => p.higherEducation = true ∧ 6 ≤ p.experienceOutsideMonths ∧ p.examPassed = false
     compliant := fun _ c => ∃ m, c = some m ∧ m ≤ 10 } : Duty Person (Option Nat)).toNorm

/-- Witness: a psychologist has worked six months as a psychologist in a health centre. On 1 September 2026 she is
employed as a stručni saradnik in an RS kindergarten, her first employment in a preschool institution; she has not
passed the examination and has done no direct educational work before. -/
def witness : Person :=
  { educatorOrAssociate := true, firstEmploymentInPreschool := true, higherEducation := true,
    experienceOutsideMonths := 6, examPassed := false, priorDirectMonths := 0 }

/-- On the window reading both norms govern the witness: she is a stručni saradnik in her first preschool
employment, and a person with higher education and six months' experience outside who has not passed. RS law requires
her to pass within ten months (by 30 June 2027); the framework law, after a year of direct educational work (from
1 September 2027). No time of passing meets both. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict (frameworkExam .window) rsExam :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl⟩,
    fun c ⟨⟨m, hc, h1, _⟩, ⟨m', hc', h2⟩⟩ => by
      subst hc
      cases hc'
      have := h1 rfl
      simp [witness] at this
      omega⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the deadline-only reading, passing in the ninth month honours both. -/
theorem no_collision_deadlineOnly : ¬ Collide (frameworkExam .deadlineOnly) rsExam witness := by
  intro ⟨_, _, h⟩
  exact h (some 9) ⟨⟨9, rfl, fun h => Reading.noConfusion h, by decide⟩, ⟨9, rfl, by decide⟩⟩

/-- Control: with six months of direct educational work before (e.g. a volunteer traineeship), passing in the
eighth month of the employment honours both, also on the window reading. -/
theorem no_collision_with_prior_work :
    ¬ Collide (frameworkExam .window) rsExam { witness with priorDirectMonths := 6 } := by
  intro ⟨_, _, h⟩
  exact h (some 8) ⟨⟨8, rfl, fun _ => by decide, by decide⟩, ⟨8, rfl, by decide⟩⟩

end BihLaw.Findings.Bih0348
