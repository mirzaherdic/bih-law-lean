import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-2501: operational plans of a Bosansko-podrinjski kanton budget user for January and the first quarter of 2026, due on 27 December 2025 under a law in force only from 29 December 2025

Formalized in MH-1866.

"E": Zakon o izvršenju Budžeta Bosansko-podrinjskog kantona Goražde za 2026. godinu (Službene novine Bosansko-podrinjskog kantona Goražde 13/25, 1/26), in force on 29 December 2025:
* čl. 20 st. 1: 'Министарство за финансије, на основу усвојеног Буџета и годишњих и кварталних планова новчаних токова исказаних по
  мјесецима, доставља буџетским корисницима инструкцију за израду приједлога оперативних планова расхода и издатака.'
* čl. 20 st. 2: 'Буџетски корисници су дужни достављати приједлоге годишњих, кварталних и мјесечних оперативних планова у складу са
  инструкцијом Министарства за финансије пет (5) дана прије почетка сљедећег мјесеца, односно тромјесечја.'
* čl. 1 and 4 st. 2: 'Буџет се односи и важи за фискалну 2026. годину'. The fiscal year is the calendar year.
* čl. 83: 'Овај Закон ступа на снагу даном објављивања …' 13/25 was published on 29 December 2025.
No paragraph gives an outcome for a proposal submitted late, and no transitional article deals with the first periods.

FBiH Zakon o budžetima (102/13 … 6/26) čl. 53 st. 2 asks for the same plans 'u skladu sa instrukcijom Ministarstva finansija' and sets no time
limit, so the five days come from E alone.

**The next period.** The duty is worded by the *next* month or quarter ('прије почетка сљедећег мјесеца, односно тромјесечја'). A plan is due for a period while that period is still ahead:
the duty for it arises when it becomes the next one (the month or quarter before it begins), or on the day E enters into force, if that is later.
On 29 December 2025 January and the first quarter of 2026 were still ahead and were the next ones, so E asked for their plans that day; the
plans had been due on 27 December 2025. The finding does not rest on extending the duty to periods already begun (as BIH-2502 would).
On the reading that E asks only for plans whose time limit falls after its entry into force the duty can be met (`meetable_if_future_only`).

A duty under the law for 2025 to submit the plan by 27 December 2025 would be another act's duty (1/25 čl. 4 st. 2: that law's
budget is the one for 2025).

Situation: a budget user, a month or quarter of 2026, and the day on which the duty for its plan arises, with the plan not submitted before. A user that
is late through its own fault, on a later day, is not such a case. The plan for the whole year ('годишњих') has no period of its own in st. 2 and is left out.
-/

namespace BihLaw.Findings.Bih2501

open BihLaw

/-- The day of publication (čl. 83). -/
def inForce : Date := ⟨2025, 12, 29⟩

/-- The months and quarters of the fiscal year 2026, counted from 0. -/
inductive Period where
  | month (m : Fin 12)
  | quarter (q : Fin 4)
  deriving DecidableEq, Repr

/-- The first month of the period, from 0. -/
def firstMonth : Period → Nat
  | .month m => m.val
  | .quarter q => 3 * q.val

def start (p : Period) : Date := ⟨2026, firstMonth p + 1, 1⟩

/-- Five days before the period begins. -/
def due (p : Period) : Date :=
  if firstMonth p = 0 then ⟨2025, 12, 27⟩ else ⟨2026, firstMonth p, Date.daysIn 2026 (firstMonth p) - 4⟩

theorem due_spec (p : Period) : (due p).Valid ∧ (due p).addDays 5 = start p := by
  cases p with
  | month m => revert m; decide
  | quarter q => revert q; decide

/-- The day on which the period becomes the next one: the period before it begins. -/
def nextFrom : Period → Date
  | .month m => if m.val = 0 then ⟨2025, 12, 1⟩ else ⟨2026, m.val, 1⟩
  | .quarter q => if q.val = 0 then ⟨2025, 10, 1⟩ else ⟨2026, 3 * q.val - 2, 1⟩

/-- The day on which the duty for the period's plan arises: it is the next period and E is in force. -/
def arises (p : Period) : Date := if nextFrom p ≤ inForce then inForce else nextFrom p

structure Situation where
  /-- čl. 5 -/
  budgetUser : Bool
  /-- The Ministry of Finance has sent its instruction (čl. 20 st. 1). -/
  instructed : Bool
  period : Period
  /-- The day on which the user stands, with the plan not submitted on any earlier day. -/
  day : Date

/-- Čl. 20 st. 2 with čl. 1, 4, 5, 20 st. 1 and čl. 83 (quoted above).

Conditions: a budget user; the instruction has been sent; the day on which the duty for the period's plan arises; the period is still ahead
('сљедећег'). Conduct: the day on which the proposal is submitted. Compliant: not later than five days before the period begins, and, since it was not
submitted before the user's present day, on that day or later. -/
def plan : Norm Situation Date :=
  { source :=
      { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
        act := "Zakon o izvršenju Budžeta Bosansko-podrinjskog kantona Goražde za 2026. godinu",
        gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/25, 1/26", article := "čl. 20 st. 2" }
    enacted := 20251229
    scope := fun s => s.budgetUser = true ∧ s.instructed = true ∧ s.day = arises s.period ∧ s.day < start s.period
    deontic := .duty fun s d => d.Valid ∧ d ≤ due s.period ∧ s.day ≤ d }

/-- A budget user on 29 December 2025, the first day of the duty, that has not submitted its proposal of the plan for the first quarter of 2026. -/
def witness : Situation := { budgetUser := true, instructed := true, period := .quarter 0, day := ⟨2025, 12, 29⟩ }

/-- For January and the first quarter, on every day E is in force: the time limit had passed when the duty arose. -/
theorem first_periods_always (p : Period) (hp : firstMonth p = 0) (day : Date) (h : inForce ≤ day) (d : Date) :
    ¬ (d.Valid ∧ d ≤ due p ∧ day ≤ d) := by
  intro ⟨_, h1, h2⟩
  have hd : due p = ⟨2025, 12, 27⟩ := by unfold due; rw [if_pos hp]
  rw [hd] at h1
  have h0 : 20251229 ≤ day.key := h
  have h1 : d.key ≤ 20251227 := h1
  have h2 : day.key ≤ d.key := h2
  omega

/-- On 29 December 2025 the quarter that begins on 1 January 2026 is the next one. Its plan was due on 27 December 2025, two days before the
law that asks for it was in force; nothing done on or after 29 December 2025 meets that. -/
theorem defect : ImpossibleDuty plan :=
  (impossibleDuty_iff (n := plan) rfl).2
    ⟨witness, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, by decide⟩, first_periods_always (.quarter 0) rfl _ (by decide)⟩

/-- The same for the plan for January. -/
theorem january : ImpossibleDutyAt plan { witness with period := .month 0 } :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, by decide⟩, first_periods_always (.month 0) rfl _ (by decide)⟩

/-- Control: the plans for all later months and quarters can be submitted in time on the day the duty for them arises. -/
theorem later_periods (p : Period) (h : firstMonth p ≠ 0) : (due p).Valid ∧ arises p ≤ due p := by
  refine ⟨(due_spec p).1, ?_⟩
  cases p with
  | month m => revert m; decide
  | quarter q => revert q; decide

/-- The reading not followed: the duty begins with the first period whose time limit is still open when E enters into force. It can then
always be met. -/
def planFutureOnly : Norm Situation Date :=
  { plan with scope := fun s => plan.scope s ∧ inForce ≤ due s.period }

theorem meetable_if_future_only : ¬ ImpossibleDuty planFutureOnly := by
  refine not_impossibleDuty_of_meetable (n := planFutureOnly) rfl ?_
  intro s h
  obtain ⟨⟨_, _, hd, _⟩, hq⟩ := h.1
  refine ⟨due s.period, (due_spec _).1, Nat.le_refl _, ?_⟩
  rw [hd]
  by_cases h0 : firstMonth s.period = 0
  · have : due s.period = ⟨2025, 12, 27⟩ := by unfold due; rw [if_pos h0]
    rw [this] at hq
    exact absurd hq (by decide)
  · exact (later_periods _ h0).2

end BihLaw.Findings.Bih2501
