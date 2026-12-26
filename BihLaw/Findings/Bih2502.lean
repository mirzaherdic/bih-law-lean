import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-2502 (rejected): operational plans of a Bosansko-podrinjski kanton budget user for January and the first quarter of 2025, under a law in force only from 3 February 2025

Formalized in MH-1866.

"E": Zakon o izvršenju Budžeta Bosansko-podrinjskog kantona Goražde za 2025. godinu (Službene novine Bosansko-podrinjskog kantona Goražde 1/25), in force on 3 February 2025:
* čl. 20 st. 1: 'Министарство за финансије на основу усвојеног Буџета и годишњих и кварталних планова новчаних токова исказаних по
  мјесецима доставља буџетским корисницима инструкцију за израду приједлога оперативних планова расхода и издатака.'
* čl. 20 st. 2: 'Буџетски корисници су дужни достављати приједлоге годишњих, кварталних и мјесечних оперативних планова у складу са
  инструкцијом Министарства за финансије пет (5) дана прије почетка сљедећег мјесеца, односно тромјесечја.'
* čl. 1 and 4 st. 2: 'Буџет се односи и важи за фискалну 2025. годину'. The fiscal year is the calendar year.
* čl. 83: 'Овај Закон ступа на снагу даном објављивања …' 1/25 was published on 3 February 2025.
No paragraph gives an outcome for a proposal submitted late, and no transitional article deals with the first periods.

FBiH Zakon o budžetima (102/13 … 6/26) čl. 53 st. 2 asks for the same plans 'u skladu sa instrukcijom Ministarstva finansija' and sets no time
limit, so the five days come from E alone.

**The next period.** The duty is worded by the *next* month or quarter ('прије почетка сљедећег мјесеца, односно тромјесечја'). A plan is due for a period while that period is still ahead:
the duty for it arises when it becomes the next one (the month or quarter before it begins), or on the day E enters into force, if that is later.
When E entered into force, on 3 February 2025, January, February and the first quarter had begun. The next month was March (plan due on 24
February) and the next quarter the second (due on 27 March). So E never asked for the plans for the earlier periods, and every plan it asks for
can be submitted in time (`not_defect`). Until then the canton was financed under the Odluka o privremenom financiranju (12/24): its čl. 3
sets a budget of its own for 1 January to 31 March 2025, and of the law for 2024 its čl. 2 st. 2 takes over only the priorities of čl. 23, not the plans.

**Why not as BIH-2477** (the Federation's law for 2025, also in force after the quarter had begun): that law says '15 dana prije početka
tromjesečja', of the quarters of its year; this one says 'сљедећег'. Read without that word, the duty would be impossible for the first quarter
(`defect_if_every_period`).

Situation: a budget user, a month or quarter of 2025, and the day on which the duty for its plan arises, with the plan not submitted before. A user that
is late through its own fault, on a later day, is not such a case. The plan for the whole year ('годишњих') has no period of its own in st. 2 and is left out.
-/

namespace BihLaw.Findings.Bih2502

open BihLaw

/-- The day of publication (čl. 83). -/
def inForce : Date := ⟨2025, 2, 3⟩

/-- The months and quarters of the fiscal year 2025, counted from 0. -/
inductive Period where
  | month (m : Fin 12)
  | quarter (q : Fin 4)
  deriving DecidableEq, Repr

/-- The first month of the period, from 0. -/
def firstMonth : Period → Nat
  | .month m => m.val
  | .quarter q => 3 * q.val

def start (p : Period) : Date := ⟨2025, firstMonth p + 1, 1⟩

/-- Five days before the period begins. -/
def due (p : Period) : Date :=
  if firstMonth p = 0 then ⟨2024, 12, 27⟩ else ⟨2025, firstMonth p, Date.daysIn 2025 (firstMonth p) - 4⟩

theorem due_spec (p : Period) : (due p).Valid ∧ (due p).addDays 5 = start p := by
  cases p with
  | month m => revert m; decide
  | quarter q => revert q; decide

/-- The day on which the period becomes the next one: the period before it begins. -/
def nextFrom : Period → Date
  | .month m => if m.val = 0 then ⟨2024, 12, 1⟩ else ⟨2025, m.val, 1⟩
  | .quarter q => if q.val = 0 then ⟨2024, 10, 1⟩ else ⟨2025, 3 * q.val - 2, 1⟩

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
        act := "Zakon o izvršenju Budžeta Bosansko-podrinjskog kantona Goražde za 2025. godinu",
        gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 1/25", article := "čl. 20 st. 2" }
    enacted := 20250203
    scope := fun s => s.budgetUser = true ∧ s.instructed = true ∧ s.day = arises s.period ∧ s.day < start s.period
    deontic := .duty fun s d => d.Valid ∧ d ≤ due s.period ∧ s.day ≤ d }

/-- Whenever the duty arises for a period still ahead, its time limit is still open. -/
theorem open_when_it_arises (p : Period) : arises p < start p → arises p ≤ due p := by
  cases p with
  | month m => revert m; decide
  | quarter q => revert q; decide

/-- The duty can be met for every month and quarter it covers: by the due day of that period. -/
theorem not_defect : ¬ ImpossibleDuty plan := by
  refine not_impossibleDuty_of_meetable (n := plan) rfl ?_
  intro s h
  obtain ⟨_, _, hd, hs⟩ := h.1
  refine ⟨due s.period, (due_spec _).1, Nat.le_refl _, ?_⟩
  rw [hd] at hs ⊢
  exact open_when_it_arises _ hs

/-- The duty is not empty: on 3 February 2025 the next month is March, and its plan is due on 24 February. -/
theorem governs_march : plan.applies { budgetUser := true, instructed := true, period := .month 2, day := ⟨2025, 2, 3⟩ } ∧
    due (.month 2) = ⟨2025, 2, 24⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, by decide⟩, by decide⟩

/-- On no day E is in force are January, February or the first quarter of 2025 a period still ahead. -/
theorem first_periods_not_ahead (day : Date) (h : inForce ≤ day) :
    ¬ day < start (.month 0) ∧ ¬ day < start (.month 1) ∧ ¬ day < start (.quarter 0) := by
  have h : 20250203 ≤ day.key := h
  refine ⟨fun hl => ?_, fun hl => ?_, fun hl => ?_⟩
  · have hl : day.key < 20250101 := hl
    omega
  · have hl : day.key < 20250201 := hl
    omega
  · have hl : day.key < 20250101 := hl
    omega

/-- The reading not followed: the duty covers every month and quarter of the fiscal year, those begun before E included. -/
def planEveryPeriod : Norm Situation Date :=
  { plan with scope := fun s => s.budgetUser = true ∧ s.instructed = true ∧ s.day = arises s.period }

theorem defect_if_every_period : ImpossibleDuty planEveryPeriod := by
  refine (impossibleDuty_iff (n := planEveryPeriod) rfl).2
    ⟨{ budgetUser := true, instructed := true, period := .quarter 0, day := ⟨2025, 2, 3⟩ },
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, ?_⟩
  intro d ⟨_, h1, h2⟩
  have h1 : d.key ≤ 20241227 := h1
  have h2 : 20250203 ≤ d.key := h2
  omega

end BihLaw.Findings.Bih2502
