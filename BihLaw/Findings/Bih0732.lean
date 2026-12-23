import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0732: exemption from the entrance examination (čl. 77 st. 9) vs enrolment in an art school only after passing it (čl. 78 st. 1): the exemption is an exception to the condition

Rejected in MH-761.

Bosansko-podrinjski kanton Goražde, Закон о средњем образовању и одгоју (Službene novine Bosansko-podrinjskog kantona
Goražde 10/11, 5/16, 9/20, 4/24, 6/25); čl. 77 and 78 as printed in 10/11:
* čl. 77 st. 8: 'Ученици који конкуришу у гимназије, техничке и сродне школе и умјетничке школе у првом конкурсном року
  полажу пријемни испит, који није елиминаторан (осим стручног дијела испита – практичног рада у умјетничким школама …), а
  чији резултати улазе у укупан број бодова сваког кандидата.'
* čl. 77 st. 9: 'Од полагања пријемног испита ослобађају се ученици који су имали одличан успјех из свих предмета, … те
  примјерно владање, као и ученици са потешкоћама у развоју који су похађали основну школу по прилагођеном наставном плану
  и програму.'
* čl. 78 st. 1: 'У средњу умјетничку и средњу вјерску школу могу се уписати ученици који су са успјехом завршили редовно
  основно образовање и одгој и ако положе пријемни испит.'

St. 9 can be read in two ways, and neither leaves a collision.
* `whole`: it releases from the examination as a whole. Its object is then the examination čl. 78 st. 1 asks for (st. 8
  names art schools among those that hold it), so it takes the released pupil out of that condition: an `Exception`. Were
  the condition kept for them, the release would have no effect in an art school.
* `nonEliminatory`: it releases only from the part that brings points, and the eliminatory practical work stays. The
  released pupil may then be enrolled only after passing that part, which is what čl. 78 st. 1 asks of them.

Modelling choices.
* Situation: an applicant to the first year. Conduct: whether the school enrols them.
* Čl. 78 st. 1 is modelled for its examination condition only; finished primary education binds the exempt pupil alike and
  is part of the situation (every applicant has it).
* St. 8 does not name religious schools. Whether st. 9 reaches them is left open: `reach` is a parameter, and the result
  holds for every value.
* `collision_without_exception` shows what the exception changes: with the two texts side by side they collide and no
  priority rule orders them.
-/

namespace BihLaw.Findings.Bih0732

inductive School where
  | gymnasium
  | technical
  | art
  | religious
  deriving Repr, DecidableEq

/-- An applicant who has successfully finished regular primary education. -/
structure Applicant where
  school : School
  /-- Excellent in every subject of the grades st. 9 names. -/
  excellent : Bool
  /-- 'примјерно владање' -/
  exemplary : Bool
  /-- A pupil with developmental difficulties taught by an adapted programme. -/
  adapted : Bool
  /-- Passed the professional part (practical work), eliminatory in art schools. -/
  practicalPassed : Bool
  /-- Passed the rest of the examination. -/
  restPassed : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о средњем образовању и одгоју",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 10/11, 5/16, 9/20, 4/24, 6/25",
    article := article }

/-- The pupils čl. 77 st. 9 releases, in the schools it reaches. -/
def Released (reach : School → Prop) (s : Applicant) : Prop :=
  reach s.school ∧ ((s.excellent = true ∧ s.exemplary = true) ∨ s.adapted = true)

/-- čl. 77 st. 9 read as an exception to the examination condition of čl. 78 st. 1. -/
def release (reach : School → Prop) : Exception Applicant :=
  { source := src "čl. 77 st. 9", holds := Released reach }

/-- What st. 9 releases from. -/
inductive Reading where
  /-- the examination as a whole -/
  | whole
  /-- the non-eliminatory part only -/
  | nonEliminatory
  deriving DecidableEq

/-- čl. 77 st. 9 as a permission. Conditions encoded: the released pupils. Allowed: enrolment without the examination
(`whole`), or without its non-eliminatory part (`nonEliminatory`). -/
def exemption (r : Reading) (reach : School → Prop) : Norm Applicant Bool :=
  { source := src "čl. 77 st. 9"
    scope := Released reach
    deontic := .permission fun s enrolled =>
      enrolled = true ∧ (r = .nonEliminatory → s.practicalPassed = true) }

/-- čl. 78 st. 1, the examination condition. Conditions encoded: an applicant to an art or a religious school. Compliant:
the pupil is enrolled only if they passed the examination they have to sit (`required`). The exceptions are a parameter. -/
def condition (exceptions : List (Exception Applicant)) (required : Applicant → Prop) : Norm Applicant Bool :=
  { source := src "čl. 78 st. 1"
    scope := fun s => s.school = .art ∨ s.school = .religious
    exceptions := exceptions
    deontic := .duty fun s enrolled => enrolled = true → required s }

/-- Both parts passed. -/
def PassedAll (s : Applicant) : Prop := s.practicalPassed = true ∧ s.restPassed = true

/-- For the narrower reading: a released pupil has only the practical part to pass, any other pupil both. -/
def PassedRequired (reach : School → Prop) (s : Applicant) : Prop :=
  s.practicalPassed = true ∧ (s.restPassed = true ∨ Released reach s)

/-- Reading `whole`: wherever the release applies it defeats the examination condition, so the two never collide. -/
theorem not_genuine (reach : School → Prop) :
    ¬ GenuineConflict (exemption .whole reach) (condition [release reach] PassedAll) := by
  intro ⟨_, h⟩
  exact not_genuine_of_defeated (.inr ⟨release reach, List.mem_singleton.mpr rfl, h.1.1.1⟩) h

/-- Reading `nonEliminatory`: what the release allows, čl. 78 st. 1 allows too. -/
theorem not_genuine_nonEliminatory (reach : School → Prop) :
    ¬ GenuineConflict (exemption .nonEliminatory reach) (condition [] (PassedRequired reach)) := by
  intro ⟨_, ⟨ha, _, _, hp, hn⟩, _⟩
  exact hn fun _ => ⟨hp.2 rfl, .inr ha.1⟩

/-- Without the exception the texts would collide with no rule between them: an excellent pupil who applies to an art
school and does not sit the examination. The conditions cross (a gymnasium applicant is under st. 9 only, a pupil who is
not excellent under čl. 78 only). -/
theorem collision_without_exception :
    GenuineConflict (exemption .whole (· ≠ .religious)) (condition [] PassedAll) :=
  ⟨⟨.art, true, true, false, false, false⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨School.noConfusion, .inl ⟨rfl, rfl⟩⟩,
      Norm.applies_of_no_exceptions rfl (.inl rfl),
      true, ⟨rfl, Reading.noConfusion⟩, fun h => Bool.noConfusion (h rfl).1⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.gymnasium, true, true, false, false, false⟩)
        ⟨School.noConfusion, .inl ⟨rfl, rfl⟩⟩ (fun h => h.elim School.noConfusion School.noConfusion))
      (not_moreSpecific_of (t := ⟨.art, false, true, false, false, false⟩)
        (.inl rfl) (fun h => h.2.elim (fun h => Bool.noConfusion h.1) Bool.noConfusion))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0732
