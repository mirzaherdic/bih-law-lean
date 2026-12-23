import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0660: a pupil whose change of programme is approved after 15 April must pass the difference subjects "најкасније до 15. априла текуће школске године" (TK Zakon o srednjem obrazovanju i odgoju čl. 63 st. 5)

Formalized in MH-736.

Закон о средњем образовању и одгоју (Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 11/20, 8/21, 11/21,
22/21, 5/22, 10/22, 11/22, 9/23, 12/23, 5/25, 18/25; the later laws applied in `corpus/`, no official consolidation of
them), čl. 63:
* st. 1: 'Ученик може прећи из једног у други образовни програм у оквиру исте струке, највише једанпут у току
  средњошколског образовања, на основу одлуке наставничког вијећа школе. Одлуком о одобравању преласка у други
  образовни програм наставничко вијеће школе утврђује и обавезу полагања разлике наставних предмета.'
* st. 2: a transfer to another school or field, 'најкасније до завршетка трећег разреда', the same second sentence.
* st. 4: continuation in a technical school after the three-year vocational school, the decision again fixing the
  difference.
* st. 5: 'Ученик којем је одобрен прелазак из једног у други образовни програм или му је одобрен наставак образовања у
  техничкој школи, утврђену разлику наставних предмета дужан је положити најкасније до 15. априла текуће школске
  године.'
* st. 6: 'Ако не положи разлику наставних предмета у року из става (5) овог члана ученик понавља разред.'
čl. 42 st. 1: 'Школска година траје од 1. септембра текуће до 31. августа наредне календарске године.'

**The reading.** 'текућа школска година' is the school year running when the transfer is approved (`Reading.approval`).
`Reading.attendance` takes instead the school year in which the pupil first attends the new programme; it changes nothing
for a transfer that takes effect at once (`attendance_impossible`). No paragraph of čl. 63 defers the effect of an
approval or closes the time for approving one within the same field; st. 2 lets it run to the end of the third grade.

**The other reading.** If 'текућа' could mean the school year after the approval (`Reading.following`), or if every
approval after 15 April took effect only from the next school year (`deferred_met`), the duty could be met. The state
framework law ties the same day to enrolment in the next grade ('Učenik se upisuje u naredni razred, a škola je dužna da
mu omogući polaganje eventualne razlike predmeta najkasnije do 15. aprila tekuće godine', Okvirni zakon o osnovnom i
srednjem obrazovanju čl. 13 st. 4). The cantonal text says neither, so the finding rests on the literal reading.
-/

namespace BihLaw.Findings.Bih0660

open BihLaw
open BihLaw.Findings.Bih0409 (not_between)

/-- The decisions st. 5 names. -/
inductive Decision where
  /-- st. 1: another programme of the same field -/
  | sameField
  /-- st. 2: another school or another field -/
  | otherSchoolOrField
  /-- st. 4: continuation in a technical school -/
  | technicalSchool
  deriving Repr, DecidableEq

/-- A pupil and the decision of the teachers' council. -/
structure Situation where
  /-- what the council approved, if anything -/
  decision : Option Decision
  /-- the number of difference subjects the decision fixes ('утврђену разлику') -/
  difference : Nat
  /-- the day of the decision -/
  approved : Date
  /-- the day the pupil starts in the new programme -/
  starts : Date
  approved_valid : approved.Valid
  starts_valid : starts.Valid

/-- The calendar year in which the school year containing `d` ends (čl. 42 st. 1: 1 September to 31 August). -/
def schoolYearEnd (d : Date) : Nat := if 9 ≤ d.month then d.year + 1 else d.year

/-- Which school year 'текуће школске године' names. -/
inductive Reading where
  /-- the one running on the day of the approval -/
  | approval
  /-- the one running when the pupil starts in the new programme -/
  | attendance
  /-- the one after the approval -/
  | following
  deriving Repr, DecidableEq

/-- 15 April of that school year. -/
def deadline (r : Reading) (s : Situation) : Date :=
  match r with
  | .approval => ⟨schoolYearEnd s.approved, 4, 15⟩
  | .attendance => ⟨schoolYearEnd s.starts, 4, 15⟩
  | .following => ⟨schoolYearEnd s.approved + 1, 4, 15⟩

/-- čl. 63 st. 5 (quoted above).

Conditions encoded: a transfer or a continuation was approved (any of the three decisions), and the decision fixed at
least one difference subject. No exception is written elsewhere in the act.

Complying (conduct: the day the last difference subject is passed): a calendar day, not before the decision, because the
decision is what fixes the difference to be passed (st. 1, 2 and 4: 'Одлуком … утврђује и обавезу полагања разлике'),
and not after 15 April of the school year the reading names. Passing on the day of the decision itself is allowed, which
only helps compliance. -/
def passDifference (r : Reading) : Norm Situation Date :=
  { source :=
      { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o srednjem obrazovanju i odgoju",
        gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 11/20, 8/21, 11/21, 22/21, 5/22, 10/22, 11/22, 9/23, 12/23, 5/25, 18/25",
        article := "čl. 63 st. 5" }
    scope := fun s => s.decision ≠ none ∧ 0 < s.difference
    deontic := .duty fun s d => d.Valid ∧ s.approved ≤ d ∧ d ≤ deadline r s }

/-- The witness: a second-grade pupil whose transfer to another programme of the same field the council approves on
4 May 2026, with effect at once, fixing two difference subjects. The school year is 2025/26; its 15 April has passed. -/
def witness : Situation :=
  { decision := some .sameField, difference := 2, approved := ⟨2026, 5, 4⟩, starts := ⟨2026, 5, 4⟩,
    approved_valid := by decide, starts_valid := by decide }

/-- An approved transfer with a difference to pass, approved after the deadline, leaves no complying day. -/
theorem impossibleAt (r : Reading) (s : Situation) (hs : (passDifference r).scope s)
    (h : deadline r s < s.approved) : ImpossibleDutyAt (passDifference r) s :=
  ⟨Norm.applies_of_no_exceptions rfl hs, fun _ hc => not_between h ⟨hc.2.2, hc.2.1⟩⟩

/-- The duty governs the witness and no day meets it: the exams would have to be passed by 15 April 2026 and not before
4 May 2026. -/
theorem defect : ImpossibleDuty (passDifference .approval) :=
  ⟨witness, impossibleAt .approval witness ⟨by decide, by decide⟩ (by decide)⟩

/-- The same for the school year in which the pupil starts in the new programme, when that is at once. -/
theorem attendance_impossible : ImpossibleDuty (passDifference .attendance) :=
  ⟨witness, impossibleAt .attendance witness ⟨by decide, by decide⟩ (by decide)⟩

/-- Control: read as 15 April of the next school year, the duty can be met after every approval. -/
theorem following_meetable : ¬ ImpossibleDuty (passDifference .following) :=
  not_impossibleDuty_of_meetable (n := passDifference .following) rfl fun s _ =>
    ⟨s.approved, s.approved_valid, Nat.le_refl _, by
      have hv := s.approved_valid
      have hd := Date.daysIn_le s.approved.year s.approved.month
      unfold Date.Valid at hv
      simp only [deadline, schoolYearEnd, Date.le_def, Date.key]
      split <;> omega⟩

/-- Control: the same approval taking effect on 1 September 2026, with the year of attendance, can be met. -/
def deferred : Situation := { witness with starts := ⟨2026, 9, 1⟩, starts_valid := by decide }

theorem deferred_met : ¬ ImpossibleDutyAt (passDifference .attendance) deferred :=
  fun h => h.2 ⟨2027, 3, 1⟩ ⟨by decide, by decide, by decide⟩

/-- Control: an approval of 2 March 2026 leaves time until 15 April on the literal reading. -/
def early : Situation :=
  { witness with approved := ⟨2026, 3, 2⟩, starts := ⟨2026, 3, 2⟩, approved_valid := by decide,
                 starts_valid := by decide }

theorem early_met : ¬ ImpossibleDutyAt (passDifference .approval) early :=
  fun h => h.2 ⟨2026, 4, 10⟩ ⟨by decide, by decide, by decide⟩

end BihLaw.Findings.Bih0660
