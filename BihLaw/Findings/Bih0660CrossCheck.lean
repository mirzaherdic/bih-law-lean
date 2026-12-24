import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0660, cross-check (MH-1111)

Second formalization, written from the claim and the text in `corpus/` only, before the first one was opened.

**The texts** (Tuzlanski kanton, Закон о средњем образовању и одгоју):

* čl. 63 st. 5: "Ученик којем је одобрен прелазак из једног у други образовни програм или му је одобрен
  наставак образовања у техничкој школи, утврђену разлику наставних предмета дужан је положити најкасније до
  15. априла текуће школске године."
* čl. 63 st. 1, 2 and 4: the approval is a decision of the teachers' council, and that decision "утврђује и
  обавезу полагања разлике наставних предмета".
* čl. 42 st. 1: "Школска година траје од 1. септембра текуће до 31. августа наредне календарске године."

**What complying means.** The pupil passes the determined difference ('утврђену разлику') on a day not later
than 15 April of the current school year. The difference exists only once the approving decision determines it, so
the exam cannot be before the decision.

**Reading.** 'Текуће школске године' is the school year running when the duty arises, on the day of the
approval (`passDuty`). The result is the same if it is the school year in which the transfer takes effect, when it
takes effect at once (`defect_by_effect`). Only if the words are read as the next 15 April after the approval,
whatever school year it falls in, can every pupil comply (`next_april_reading_meetable`); the article does not say
that, and for an approval in May that day lies in the following school year, not in the current one.

**Searched for a way out.** Čl. 83 leaves the organisation and time of exams to a rulebook of the minister
(st. 9), which cannot move a deadline of the law. Čl. 79 gives August and September dates for the 'поправни испит'
only. Čl. 72 st. 2 (leaving the school at the latest two months before the end of teaching) concerns a change of
residence and another school, not a change of programme in the same school.
-/

namespace BihLaw.Findings.Bih0660CrossCheck

open BihLaw

/-- The calendar year in which the school year running on `d` ends (čl. 42 st. 1: 1 September to 31 August). -/
def schoolYearEnd (d : Date) : Nat := if 9 ≤ d.month then d.year + 1 else d.year

/-- 15 April of the school year running on `d`. -/
def aprilDeadline (d : Date) : Date := ⟨schoolYearEnd d, 4, 15⟩

/-- What the teachers' council approved. -/
inductive Approval where
  /-- st. 1: another programme 'у оквиру исте струке' (in the same school; st. 2 has the different one) -/
  | sameField
  /-- st. 2: another programme 'у оквиру различите школе или различите струке' -/
  | otherSchoolOrField
  /-- st. 4: continuing in a technical school after a completed three-year vocational school -/
  | technicalSchool
  deriving DecidableEq

structure Situation where
  approval : Approval
  /-- the day of the teachers' council's decision, which also determines the difference -/
  approvalDay : Date
  /-- the day the transfer takes effect -/
  effectDay : Date
  /-- number of subjects the decision determines as the difference -/
  differenceSubjects : Nat
  /-- grade attended (1 to 4) -/
  grade : Nat
  /-- changes of programme already made ('највише једанпут у току средњошколског образовања') -/
  earlierTransfers : Nat
  /-- st. 2: met the enrolment conditions of the new programme when enrolling in secondary school -/
  metEnrolmentConditions : Bool
  /-- st. 2: 'uz prethodnu suglasnost Ministarstva' -/
  ministryConsent : Bool
  /-- st. 4: vocational school of the same field completed, the grades and conduct st. 4 asks for -/
  technicalConditions : Bool

/-- The conditions of st. 1, 2 and 4 for the approval. St. 1 sets no time limit; st. 2 allows the transfer
'најкасније до завршетка трећег разреда'. -/
def LawfullyApproved (s : Situation) : Prop :=
  match s.approval with
  | .sameField => s.earlierTransfers = 0
  | .otherSchoolOrField =>
      s.earlierTransfers = 0 ∧ s.grade ≤ 3 ∧ s.metEnrolmentConditions = true ∧ s.ministryConsent = true
  | .technicalSchool => s.technicalConditions = true

/-- The day the pupil passes the last exam of the difference. -/
structure Conduct where
  passedOn : Date

/-- Passed after the decision that determines the difference, and by the deadline `d`. -/
def PassedBy (d : Situation → Date) (s : Situation) (c : Conduct) : Prop :=
  s.approvalDay ≤ c.passedOn ∧ c.passedOn ≤ d s

/-- Čl. 63 st. 5 with the deadline `d`. Conditions: a lawfully approved transfer or continuation (st. 1, 2, 4),
taking effect not before its approval, and a difference that was determined. The act makes no exception. -/
def passDutyBy (d : Situation → Date) : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Tuzlanski", rank := .law
      act := "Закон о средњем образовању и одгоју"
      gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 11/20, 8/21, 11/21, 22/21, 5/22, 10/22, 11/22, 9/23, 12/23, 5/25, 18/25"
      article := "čl. 63 st. 5" }
  scope := fun s => LawfullyApproved s ∧ s.approvalDay ≤ s.effectDay ∧ 0 < s.differenceSubjects
  deontic := .duty (PassedBy d)

/-- Čl. 63 st. 5 as written: 15 April of the school year running when the transfer is approved. -/
def passDuty : Norm Situation Conduct := passDutyBy fun s => aprilDeadline s.approvalDay

/-- The duty is impossible for every pupil whose approval comes after the deadline. -/
theorem impossibleAt_of_late {d : Situation → Date} {s : Situation} (hs : (passDutyBy d).scope s)
    (hlate : d s < s.approvalDay) : ImpossibleDutyAt (passDutyBy d) s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hs, ?_⟩
  intro c ⟨h1, h2⟩
  rw [Date.le_def] at h1 h2
  rw [Date.lt_def] at hlate
  omega

/-- A second-grade pupil whose first change of programme in the same field and school the council approves on
4 May 2026, at once, with two difference subjects. -/
def pupil : Situation :=
  { approval := .sameField, approvalDay := ⟨2026, 5, 4⟩, effectDay := ⟨2026, 5, 4⟩, differenceSubjects := 2
    grade := 2, earlierTransfers := 0, metEnrolmentConditions := true, ministryConsent := false
    technicalConditions := false }

theorem pupil_scope (d : Situation → Date) : (passDutyBy d).scope pupil :=
  ⟨rfl, by decide, by decide⟩

theorem pupil_deadline : aprilDeadline pupil.approvalDay = ⟨2026, 4, 15⟩ := by decide

/-- Witness: `pupil`. The school year 2025/26 runs, its 15 April has passed, and the difference to be passed was
determined only on 4 May: no exam day is both after the decision and within the deadline. -/
theorem defect : ImpossibleDuty passDuty :=
  ⟨pupil, impossibleAt_of_late (pupil_scope _) (by decide)⟩

/-- The same if 'текуће' is the school year in which the transfer takes effect. -/
theorem defect_by_effect : ImpossibleDuty (passDutyBy fun s => aprilDeadline s.effectDay) :=
  ⟨pupil, impossibleAt_of_late (pupil_scope _) (by decide)⟩

/-- An approval on or before 15 April leaves a day to comply: the defect is confined to later ones. -/
theorem meetable_if_in_time {s : Situation} (h : s.approvalDay ≤ aprilDeadline s.approvalDay) :
    ¬ ImpossibleDutyAt passDuty s :=
  fun hi => hi.2 ⟨s.approvalDay⟩ ⟨Nat.le_refl _, h⟩

/-- The first 15 April on or after `d`, in whatever school year. -/
def nextApril (d : Date) : Date :=
  if d ≤ ⟨d.year, 4, 15⟩ then ⟨d.year, 4, 15⟩ else ⟨d.year + 1, 4, 15⟩

/-- The reading not taken: with the next 15 April as the deadline, every pupil approved on a day of the calendar
can comply. -/
theorem next_april_reading_meetable {s : Situation} (hv : s.approvalDay.Valid) :
    ¬ ImpossibleDutyAt (passDutyBy fun s => nextApril s.approvalDay) s := by
  intro hi
  refine hi.2 ⟨s.approvalDay⟩ ⟨Nat.le_refl _, ?_⟩
  show s.approvalDay ≤ nextApril s.approvalDay
  unfold nextApril
  split
  · assumption
  · have hd := Date.daysIn_le s.approvalDay.year s.approvalDay.month
    obtain ⟨_, _, _, _⟩ := hv
    rw [Date.le_def]
    simp only [Date.key]
    omega

end BihLaw.Findings.Bih0660CrossCheck
