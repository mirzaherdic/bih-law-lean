import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-1404: the next candidate from the reserve list after a failed probation (TK Zakon o državnoj službi čl. 80 st. 5), when the list is no longer kept (čl. 78 st. 5)

Закон о државној служби у Тузланском кантону (Službene novine Tuzlanskog kantona 11/24 – prečišćeni tekst), employees
('намјештеници'). Formalized in MH-1018.

* Čl. 78 st. 3: "Примљени кандидат се обавјештава о датуму ступања на посао након што рјешење о пријему у радни однос постане
  коначно."
* Čl. 78 st. 5: "Кандидати који нису примљени у радни однос, а испуњавају све услове јавног огласа, представљају резервну листу
  успјешних кандидата и та листа се чува три мјесеца од дана коначности рјешења о пријему намјештеника, а најдуже до истека
  пробног рада."
* Čl. 80 st. 1: "Када се ради о првом запошљавању у органима државне службе намјештеник пролази раздобље пробног рада, које
  обухвата вријеме увођења у посао и вријеме обављања дужности и укупно траје три мјесеца, …"
* Čl. 80 st. 4: "… ако је оцјена незадовољавајућа доноси рјешење о престанку радног односа том намјештенику."
* Čl. 80 st. 5: "У случају доношења рјешења о престанку радног односа намјештенику из разлога утврђених у ставу (4) овог члана,
  руководилац органа државне службе прима у радни однос кандидата са листе из члана 78. став (5) овог закона, …"
* Čl. 80 st. 6: no probation for trainees, persons in training and persons employed for a fixed time (čl. 81, 84).

**The clash of periods.** Both periods last three months; the list's runs from the day the employment decision became final, the
probation from the day the employee starts, which is notified only after that. So whenever the employee starts on a later day
and serves the whole probation, the list has lapsed before the dismissal (`full_probation_impossible`).

**The reading.** A candidate is employed 'са листе' only while the list is kept: 'чува се … а најдуже до' sets the end of the
list, and čl. 80 st. 5 refers to that very list. If the period only bound the body to keep the document and a candidate could
still be called from it later, the duty could be met (`meetable_if_list_usable_later`).
-/

namespace BihLaw.Findings.Bih1404

open BihLaw
open BihLaw.Findings.Bih0409 (plusMonths)

/-- How the employee was taken on (čl. 80 st. 6). -/
inductive Status where
  | regular
  /-- a trainee or a person in professional training (čl. 84) -/
  | trainee
  /-- employed for a fixed time under čl. 81 -/
  | fixedTerm
  deriving DecidableEq

/-- An employee taken on after a public advertisement and dismissed. -/
structure Situation where
  status : Status
  /-- first employment in the civil service bodies (čl. 80 st. 1) -/
  firstEmployment : Bool
  /-- the grade of the probation is unsatisfactory (čl. 80 st. 3, 4) -/
  unsatisfactory : Bool
  /-- candidates of the public advertisement who met all conditions and were not employed (čl. 78 st. 5) -/
  reserve : Nat
  /-- the day the employment decision became final -/
  final : Date
  /-- the day the employee started work -/
  starts : Date
  /-- the day of the decision ending the employment -/
  dismissed : Date
  final_valid : final.Valid
  starts_valid : starts.Valid
  dismissed_valid : dismissed.Valid
  /-- the start is notified only after the decision is final (čl. 78 st. 3) -/
  starts_after : final ≤ starts
  dismissed_after : starts ≤ dismissed

/-- Čl. 80 st. 1: three months from the start. -/
def probationEnd (s : Situation) : Date := plusMonths s.starts 3

/-- Čl. 78 st. 5: the list is kept on day `d`: three months from finality, at the longest until the probation ends. -/
def listKept (s : Situation) (d : Date) : Prop := d ≤ plusMonths s.final 3 ∧ d ≤ probationEnd s

def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о државној служби у Тузланском кантону",
    gazette := "Službene novine Tuzlanskog kantona 11/24 – prečišćeni tekst", article }

/-- Čl. 80 st. 5 (quoted above).

Conditions encoded: first employment, so a probation (st. 1); an unsatisfactory grade, for which the employment was ended
(st. 4); and someone on the reserve list, so that its being empty is not what makes the duty impossible. Exception: st. 6.

Complying (conduct: the day a candidate from the list is employed): a calendar day, not before the decision ending the
employment, which is the case the duty arises in ('У случају доношења рјешења о престанку радног односа'), and on which the
list of čl. 78 st. 5 is still kept. -/
def employFromList : Norm Situation Date :=
  { source := src "čl. 80 st. 5",
    scope := fun s => s.firstEmployment = true ∧ s.unsatisfactory = true ∧ 0 < s.reserve,
    exceptions := [{ source := src "čl. 80 st. 6", holds := fun s => s.status ≠ .regular }],
    deontic := .duty fun s d => d.Valid ∧ s.dismissed ≤ d ∧ listKept s d }

/-- Three months later keeps the order of days. -/
theorem plusMonths_lt {a b : Date} (ha : a.Valid) (hb : b.Valid) (h : a < b) : plusMonths a 3 < plusMonths b 3 := by
  have hl := (Date.lt_iff_lex ha hb).1 h
  have da := Date.daysIn_le a.year a.month
  have db := Date.daysIn_le b.year b.month
  obtain ⟨_, _, _, _⟩ := ha
  obtain ⟨_, _, _, _⟩ := hb
  have ca : (a.month - 1 + 3) / 12 = 0 ∨ (a.month - 1 + 3) / 12 = 1 := by omega
  have cb : (b.month - 1 + 3) / 12 = 0 ∨ (b.month - 1 + 3) / 12 = 1 := by omega
  simp only [Date.lt_def, Date.key, plusMonths]
  rcases hl with hl | ⟨hy, hl | ⟨hm, hl⟩⟩ <;> rcases ca with ca | ca <;> rcases cb with cb | cb <;> omega

/-- Whenever the employee started after the day of finality and served the whole probation, no day complies. -/
theorem full_probation_impossible (s : Situation) (ha : employFromList.applies s) (hs : s.final < s.starts)
    (hd : probationEnd s ≤ s.dismissed) : ImpossibleDutyAt employFromList s := by
  refine ⟨ha, fun d hc => ?_⟩
  have h1 : plusMonths s.final 3 < plusMonths s.starts 3 := plusMonths_lt s.final_valid s.starts_valid hs
  have h2 : plusMonths s.starts 3 ≤ s.dismissed := hd
  have h3 : s.dismissed ≤ d := hc.2.1
  have h4 : d ≤ plusMonths s.final 3 := hc.2.2.1
  simp only [Date.lt_def, Date.le_def] at h1 h2 h3 h4
  omega

/-- The witness: the employment decision became final on 1 March 2027, the employee started on 5 March, served the whole
probation and was dismissed on 5 June for an unsatisfactory grade; two candidates are on the reserve list. -/
def witness : Situation :=
  { status := .regular, firstEmployment := true, unsatisfactory := true, reserve := 2,
    final := ⟨2027, 3, 1⟩, starts := ⟨2027, 3, 5⟩, dismissed := ⟨2027, 6, 5⟩,
    final_valid := by decide, starts_valid := by decide, dismissed_valid := by decide,
    starts_after := by decide, dismissed_after := by decide }

theorem governs (s : Situation) (h : employFromList.scope s) (hr : s.status = .regular) : employFromList.applies s := by
  refine ⟨h, fun e he => ?_⟩
  cases he with
  | head => exact fun hn => hn hr
  | tail _ h => cases h

/-- The duty governs the witness and no day meets it: the list was kept until 1 June 2027, the case for using it arose on
5 June. -/
theorem defect : ImpossibleDuty employFromList :=
  ⟨witness, full_probation_impossible witness (governs _ ⟨rfl, rfl, by decide⟩ rfl) (by decide) (by decide)⟩

/-- Control: graded and dismissed on 20 May, within the probation (čl. 80 st. 2 lets the grade be given while it runs), the
duty can be met. -/
def early : Situation :=
  { witness with dismissed := ⟨2027, 5, 20⟩, dismissed_valid := by decide, dismissed_after := by decide }

theorem early_met : ¬ ImpossibleDutyAt employFromList early :=
  fun h => h.2 ⟨2027, 5, 25⟩ ⟨by decide, by decide, by decide, by decide⟩

/-- Control: had the employee started on the very day of finality, the last day of the probation would still find the list. -/
def sameDay : Situation :=
  { witness with starts := ⟨2027, 3, 1⟩, dismissed := ⟨2027, 6, 1⟩, starts_valid := by decide,
                 dismissed_valid := by decide, starts_after := by decide, dismissed_after := by decide }

theorem sameDay_met : ¬ ImpossibleDutyAt employFromList sameDay :=
  fun h => h.2 ⟨2027, 6, 1⟩ ⟨by decide, by decide, by decide, by decide⟩

/-- The reading not taken: the period binds the body to keep the document, and a candidate may be called from it later. -/
def employFromOldList : Norm Situation Date :=
  { employFromList with deontic := .duty fun s d => d.Valid ∧ s.dismissed ≤ d }

theorem meetable_if_list_usable_later : ¬ ImpossibleDuty employFromOldList :=
  not_impossibleDuty_of_meetable (n := employFromOldList) rfl fun s _ => ⟨s.dismissed, s.dismissed_valid, Nat.le_refl _⟩

end BihLaw.Findings.Bih1404
