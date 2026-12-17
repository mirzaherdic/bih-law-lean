import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Collective

/-!
# BIH-0307 (rejected): hours for mentoring trainees and leading the subject group (RS Pravilnik o 40-časovnoj radnoj sedmici u srednjoj školi čl. 16 st. 1–2, čl. 17) vs one or two hours in total for the listed tasks (čl. 12 st. 2, as replaced by 80/25)

Правилник о 40-часовној радној седмици у средњој школи (Republika Srpska; Službeni glasnik Republike Srpske 82/21,
74/22, 70/23, 80/25; the Ministry's copies, amendments applied in `corpus/`). Formalized in MH-147.

čl. 12 st. 2: 'У oквиру 40-чaсoвнe седмицe нaстaвник мoжe имaти укупно jeдaн или двa чaсa седмично кooрдинaциje сa
сaвjeтoм учeникa, сaвjeтoм рoдитeљa, вoђeња стручнoг aктивa, пoслoва мeнтoрa припрaвнику, прaћeња и урeднoг вoђeња
пeдaгoшкe дoкумeнтaциje.'
čl. 16 st. 1: 'Нaстaвник кojи oбaвљa пoслoвe мeнтoрa припрaвнику имa jeдaн чaс седмично зa мeнтoрствo једног
приправника.' St. 2: 'Jeдaн нaстaвник мoжe бити мeнтoр за највише два припрaвника.'
čl. 17: 'Нaстaвник кojи рукoвoди стручним aктивoм у кojeм имa нajмaњe три нaстaвникa имa jeдaн чaс седмично зa
рукoвoђeњe aктивoм.'
čl. 24 st. 3: 'Кoд изрaдe рjeшeњa из стaвa 1. oвoг члaнa школа примjeњује oдрeдбe oвoг прaвилникa.'

Why rejected.
* **No pair collides where it is not settled, and no pair collides at all within čl. 16 st. 2.** The mentoring hours
  alone are at most two (two trainees), the group hour alone is one; each fits the cap of two (`mentor_cap_compatible`,
  `group_cap_compatible`). Only the three provisions together, for a group leader who mentors two trainees, ask for
  three hours where the cap allows two (`joint_conflict`). That is a joint conflict of three norms, which
  `docs/collective.md` ("Recording") says is not recorded as a `duty_conflict` of two of them.
* **Lex specialis settles each pair.** čl. 12 st. 2 governs every teacher's 40-hour week; čl. 16 st. 1 only a teacher
  who mentors a trainee, čl. 17 only one who leads a group of at least three. One act, rank and legal order, no
  priority clause: the narrower rule prevails (`settled`), so the mentoring and group hours are given and the cap of
  čl. 12 st. 2 limits what is left of its list (coordination with the councils, documentation). Hence even the
  three-norm clash is no genuine joint conflict (`not_genuine_joint`).
* The candidate's reading (čl. 12 st. 2, the later wording of 80/25, meant to cap the mentoring and group hours too)
  is the alternative; provisions of one consolidated act are not ordered by *posterior* (`docs/method.md`), and the
  2021 wording of čl. 12 is not in `corpus/`.

Modelling choices.
* Situation: a teacher's 40-hour week (the rješenje of čl. 24): the number of trainees the teacher mentors, whether
  the teacher leads a subject group, and the group's size.
* Conduct: the weekly hours the rješenje gives for mentoring, for leading the group, and for the other tasks of čl. 12
  st. 2.
* čl. 12 st. 2 'мoжe имaти укупно jeдaн или двa' is read as a ceiling of two hours for all its tasks together (the
  candidate's reading, the one under which anything collides).
-/

namespace BihLaw.Findings.Bih0307

open BihLaw.Collective

/-- A teacher's 40-hour week. -/
structure Week where
  /-- Trainees the teacher mentors (čl. 16). -/
  trainees : Nat
  /-- The teacher leads a subject group (стручни актив, čl. 17). -/
  leadsGroup : Bool
  /-- Teachers in that group. -/
  groupSize : Nat
  deriving Repr

/-- The weekly hours the rješenje gives. -/
structure Hours where
  /-- For mentoring trainees (čl. 16 st. 1; 'пoслoва мeнтoрa припрaвнику' in čl. 12 st. 2). -/
  mentoring : Nat
  /-- For leading the group (čl. 17; 'вoђeња стручнoг aктивa' in čl. 12 st. 2). -/
  group : Nat
  /-- For the other tasks of čl. 12 st. 2 (coordination with the councils, pedagogical documentation). -/
  other : Nat
  deriving Repr

def act : String := "Правилник о 40-часовној радној седмици у средњој школи"

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act,
    gazette := "Službeni glasnik Republike Srpske 82/21, 74/22, 70/23, 80/25", article }

/-- čl. 12 st. 2: "… нaстaвник мoжe имaти укупно jeдaн или двa чaсa седмично кooрдинaциje …, вoђeња стручнoг aктивa,
пoслoва мeнтoрa припрaвнику, прaћeња и урeднoг вoђeња пeдaгoшкe дoкумeнтaциje."

Conditions encoded: every teacher's 40-hour week. Compliant: the listed tasks together get at most two hours. -/
def cap : Norm Week Hours :=
  { source := src "čl. 12 st. 2"
    scope := fun _ => True
    deontic := .duty fun _ h => h.mentoring + h.group + h.other ≤ 2 }

/-- čl. 16 st. 1: "Нaстaвник кojи oбaвљa пoслoвe мeнтoрa припрaвнику имa jeдaн чaс седмично зa мeнтoрствo једног
приправника."

Conditions encoded: the teacher mentors at least one trainee. Compliant: one hour per trainee. -/
def mentor : Norm Week Hours :=
  { source := src "čl. 16 st. 1"
    scope := fun w => 1 ≤ w.trainees
    deontic := .duty fun w h => h.mentoring = w.trainees }

/-- čl. 17: "Нaстaвник кojи рукoвoди стручним aктивoм у кojeм имa нajмaњe три нaстaвникa имa jeдaн чaс седмично зa
рукoвoђeњe aктивoм."

Conditions encoded: the teacher leads a group of at least three teachers. Compliant: one hour for it. -/
def group : Norm Week Hours :=
  { source := src "čl. 17"
    scope := fun w => w.leadsGroup = true ∧ 3 ≤ w.groupSize
    deontic := .duty fun _ h => h.group = 1 }

/-- A teacher with no trainee and no group: under čl. 12 st. 2 only. -/
def plain : Week := { trainees := 0, leadsGroup := false, groupSize := 0 }

theorem mentor_moreSpecific : MoreSpecific mentor cap :=
  ⟨fun _ _ => trivial, plain, trivial, fun h => by simp [mentor, plain] at h⟩

theorem group_moreSpecific : MoreSpecific group cap :=
  ⟨fun _ _ => trivial, plain, trivial, fun h => Bool.noConfusion h.1⟩

/-- Lex specialis within one act settles each pair for the narrower rule: čl. 16 st. 1 and čl. 17 over čl. 12 st. 2. -/
theorem settled : Settled mentor cap ∧ Settled group cap :=
  ⟨settled_specialis_within_act rfl rfl rfl mentor_moreSpecific
      (fun _ h => h) (fun _ h => h) (fun _ h => h),
    settled_specialis_within_act rfl rfl rfl group_moreSpecific
      (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Neither pair is a genuine conflict in any situation. -/
theorem not_genuine (w : Week) : ¬ GenuineConflictAt mentor cap w ∧ ¬ GenuineConflictAt group cap w :=
  ⟨fun hg => not_genuine_of_settled (Or.inl settled.1) hg,
    fun hg => not_genuine_of_settled (Or.inl settled.2) hg⟩

/-- Within čl. 16 st. 2 (at most two trainees) the mentoring hours and the cap can always be honoured together. -/
theorem mentor_cap_compatible (w : Week) (h2 : w.trainees ≤ 2) :
    ¬ Collide mentor cap w :=
  fun ⟨_, _, hc⟩ => hc ⟨w.trainees, 0, 0⟩ ⟨rfl, by show w.trainees + 0 + 0 ≤ 2; omega⟩

/-- The group hour and the cap can always be honoured together. -/
theorem group_cap_compatible (w : Week) : ¬ Collide group cap w :=
  fun ⟨_, _, hc⟩ => hc ⟨0, 1, 0⟩ ⟨rfl, show 0 + 1 + 0 ≤ 2 by decide⟩

/-- A group leader (group of five) who mentors two trainees. -/
def witness : Week := { trainees := 2, leadsGroup := true, groupSize := 5 }

theorem cap_ne_mentor : cap ≠ mentor := by
  intro h; have := congrArg (fun n : Norm Week Hours => n.source.article) h
  exact absurd this (by decide)

/-- The three together cannot be honoured for the witness: two mentoring hours and one group hour exceed two. -/
theorem joint_conflict : JointConflictAt [cap, mentor, group] witness := by
  intro ⟨h, hc⟩
  have h1 := (honours_duty rfl witness h).1 (hc cap ⟨by simp, Norm.applies_of_no_exceptions rfl trivial⟩)
  have h2 := (honours_duty rfl witness h).1 (hc mentor ⟨by simp, Norm.applies_of_no_exceptions rfl (show 1 ≤ 2 by decide)⟩)
  have h3 := (honours_duty rfl witness h).1 (hc group ⟨by simp, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩⟩)
  simp only [witness] at h1 h2 h3
  omega

/-- … but it is no genuine joint conflict: čl. 16 st. 1 is settled over čl. 12 st. 2. -/
theorem not_genuine_joint : ¬ GenuineJointConflictAt [cap, mentor, group] witness :=
  not_genuineJoint_of_settled (a := mentor) (b := cap)
    ⟨by simp, Norm.applies_of_no_exceptions rfl (show 1 ≤ 2 by decide)⟩
    ⟨by simp, Norm.applies_of_no_exceptions rfl trivial⟩
    (Ne.symm cap_ne_mentor) settled.1

end BihLaw.Findings.Bih0307
