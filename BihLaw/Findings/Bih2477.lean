import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-2477: the quarterly operative plan of a federal budget user for the first quarter of 2025, due on 17 December 2024 under a law in force only from 1 February 2025

Formalized in MH-1860.

Zakon o izvršavanju Budžeta Federacije Bosne i Hercegovine za 2025. godinu (Službene novine Federacije BiH 7/25):
* čl. 8 st. 1: 'Budžetski korisnici su dužni Ministarstvu finansija dostavljati tromjesečne operativne planove za izvršenje Budžeta 15 dana
  prije početka tromjesečja. Tromjesečni planovi su okvirni planovi.'
* čl. 1: 'Budžet' is the budget of the Federation for 2025.
* čl. 51: 'Ovaj Zakon stupa na snagu narednog dana od dana objavljivanja u "Službenim novinama Federacije BiH", a primjenjivat će se za
  fiskalnu 2025. godinu.' 7/25 is dated 31 January 2025, so in force on 1 February 2025.
* čl. 8 st. 3 lets the Ministry set a missing plan, but only a monthly one. No transitional article deals with the first quarter.

Zakon o budžetima u Federaciji Bosne i Hercegovine (102/13 … 6/26):
* čl. 2 tač. 20: the fiscal year is 1 January to 31 December.
* čl. 53 st. 2: users deliver 'prijedloge godišnjih, kvartalnih i mjesečnih operativnih planova u skladu sa instrukcijom Ministarstva
  finansija'. It sets no time limit, so the 15 days do not come from it.
* čl. 35 st. 9: what was collected and spent under temporary financing is taken into the budget of the current year. So the first quarter
  belongs to the budget of 2025 although that budget was adopted during it.

**What the finding rests on.** The law governs the whole fiscal year 2025, and its first quarter is one of the quarters of čl. 8 st. 1: no
article leaves it out. On the other reading, that the law asks only for plans whose time limit falls after its entry into force, the duty
can always be met (`meetable_if_future_only`).

The budget execution law for 2024 was not read; if it asked for the plan by the same day, that was its duty, not this one.
-/

namespace BihLaw.Findings.Bih2477

open BihLaw

/-- 7/25 is dated 31 January 2025; in force on the next day (čl. 51). -/
def inForce : Date := Date.addDays ⟨2025, 1, 31⟩ 1
theorem inForce_eq : inForce = ⟨2025, 2, 1⟩ := by decide

/-- The quarters of the fiscal year 2025. -/
inductive Quarter where
  | first
  | second
  | third
  | fourth
  deriving DecidableEq, Repr

def start : Quarter → Date
  | .first => ⟨2025, 1, 1⟩
  | .second => ⟨2025, 4, 1⟩
  | .third => ⟨2025, 7, 1⟩
  | .fourth => ⟨2025, 10, 1⟩

/-- The last day for delivery: 15 days before the quarter begins. -/
def due : Quarter → Date
  | .first => ⟨2024, 12, 17⟩
  | .second => ⟨2025, 3, 17⟩
  | .third => ⟨2025, 6, 16⟩
  | .fourth => ⟨2025, 9, 16⟩

theorem due_spec (q : Quarter) : (due q).Valid ∧ (due q).addDays 15 = start q := by
  cases q <;> decide

/-- A body, a quarter of 2025, and the first day from which the plan can still be delivered. -/
structure Situation where
  /-- A budget user of the Federation. -/
  budgetUser : Bool
  quarter : Quarter
  /-- The day on which the user stands, with the plan not delivered on any earlier day. -/
  day : Date

/-- Čl. 8 st. 1 with čl. 1 and 51 (quoted above).

Conditions encoded: a budget user; a quarter of the fiscal year 2025 (the situation type); the law is in force. Conduct: the day on which the
plan is delivered. Compliant: not later than 15 days before the quarter begins; and a plan not delivered before the user's present day is
delivered on that day or later. -/
def plan : Norm Situation Date :=
  { source :=
      { jurisdiction := .fbih, rank := .law,
        act := "Zakon o izvršavanju Budžeta Federacije Bosne i Hercegovine za 2025. godinu",
        gazette := "Službene novine Federacije BiH 7/25", article := "čl. 8 st. 1" }
    enacted := 20250201
    scope := fun s => s.budgetUser = true ∧ inForce ≤ s.day
    deontic := .duty fun s d => d.Valid ∧ d ≤ due s.quarter ∧ s.day ≤ d }

/-- A budget user on 1 February 2025, the first day of the duty, that has not delivered its plan for the first quarter. -/
def witness : Situation := { budgetUser := true, quarter := .first, day := ⟨2025, 2, 1⟩ }

/-- For every user on every day the law is in force: the time limit for the first quarter had passed when the duty arose. -/
theorem first_quarter_always (s : Situation) (hq : s.quarter = .first) (h : inForce ≤ s.day) (d : Date) :
    ¬ (d.Valid ∧ d ≤ due s.quarter ∧ s.day ≤ d) := by
  intro ⟨_, h1, h2⟩
  rw [hq] at h1
  have h0 : 20250201 ≤ s.day.key := h
  have h1 : d.key ≤ 20241217 := h1
  have h2 : s.day.key ≤ d.key := h2
  omega

/-- The plan was due on 17 December 2024; nothing done on or after 1 February 2025 meets that. -/
theorem defect : ImpossibleDuty plan :=
  (impossibleDuty_iff (n := plan) rfl).2
    ⟨witness, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, first_quarter_always witness rfl (by decide)⟩

/-- Control: on the day the law entered into force the plans for the other three quarters could be delivered in time. -/
theorem other_quarters (q : Quarter) (h : q ≠ .first) : ∃ d : Date, d.Valid ∧ d ≤ due q ∧ inForce ≤ d := by
  refine ⟨due q, (due_spec q).1, Nat.le_refl _, ?_⟩
  cases q with
  | first => exact absurd rfl h
  | second => decide
  | third => decide
  | fourth => decide

/-- The reading not followed: the duty begins with the first quarter whose time limit is still open when the law enters into force. Asked on
that first day, it can always be met. -/
def planFutureOnly : Norm Situation Date :=
  { plan with scope := fun s => s.budgetUser = true ∧ s.day = inForce ∧ inForce ≤ due s.quarter }

theorem meetable_if_future_only : ¬ ImpossibleDuty planFutureOnly := by
  refine not_impossibleDuty_of_meetable (n := planFutureOnly) rfl ?_
  intro s h
  obtain ⟨_, hd, hq⟩ := h.1
  exact ⟨due s.quarter, (due_spec _).1, Nat.le_refl _, by rw [hd]; exact hq⟩

end BihLaw.Findings.Bih2477
