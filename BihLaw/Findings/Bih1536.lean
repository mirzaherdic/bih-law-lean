import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-1536: the quarterly financial plan of a Zapadnohercegovački kanton budget user for the first quarter of 2026, due six days before the law that asks for it entered into force

Formalized in MH-1064.

Zakon o izvršavanju Proračuna Županije Zapadnohercegovačke za 2026. godinu (Narodne novine ŽZH 28/25, 14/26):
* čl. 12 st. 1: 'Proračunski korisnici su dužni Ministarstvu financija dostavljati tromjesečne financijske planove za izvršenje Proračuna 15
  dana prije početka tromjesečja. Tromjesečni planovi su okvirni planovi.'
* čl. 1: 'Proračun' is the canton's budget for 2026. Čl. 2 st. 1: budget users are the ministries, administrations and others in the register.
* čl. 65: 'Ovaj Zakon stupa na snagu narednog dana od dana objavljivanja u ''Narodnim novinama Županije Zapadnohercegovačke'', a
  primjenjivat će se na fiskalnu 2026. godinu.' 28/25 is dated 22 December 2025, so in force on 23 December 2025.
* čl. 12 st. 3 lets the Ministry set a missing plan, but only a monthly one.

Zakon o proračunima u Županiji Zapadnohercegovačkoj (30/20, 41/23, 12/25, 8/26):
* čl. 2 st. 1 tač. i: the fiscal year is 1 January to 31 December.
* čl. 51 st. 2: users deliver 'prijedloge godišnjih, kvartalnih i mjesečnih operativnih planova sukladno instrukciji Ministarstva
  financija'. It sets no time limit, so the 15 days do not come from it.
* čl. 32 st. 5: the Assembly adopts the budget by 31 December; čl. 7 st. 2: the budget execution law is adopted with the budget. So a law of
  this wording, adopted in the last two weeks of the year, always meets the case.

**What the finding rests on.** The law governs the whole fiscal year 2026, and its first quarter is one of the quarters of čl. 12 st. 1: no
article leaves it out. On the other reading, that the law asks only for plans whose time limit falls after its entry into force, the
duty can always be met (`meetable_if_future_only`).

A user that had delivered such a plan by 17 December without being bound by this law is not the witness. The budget execution law for 2025 was
not read; if it asked for the plan by the same day, that was its duty, not this one.
-/

namespace BihLaw.Findings.Bih1536

open BihLaw

/-- 28/25 is dated 22 December 2025; in force on the next day (čl. 65). -/
def inForce : Date := Date.addDays ⟨2025, 12, 22⟩ 1
theorem inForce_eq : inForce = ⟨2025, 12, 23⟩ := by decide

/-- The quarters of the fiscal year 2026. -/
inductive Quarter where
  | first
  | second
  | third
  | fourth
  deriving DecidableEq, Repr

def start : Quarter → Date
  | .first => ⟨2026, 1, 1⟩
  | .second => ⟨2026, 4, 1⟩
  | .third => ⟨2026, 7, 1⟩
  | .fourth => ⟨2026, 10, 1⟩

/-- The last day for delivery: 15 days before the quarter begins. -/
def due : Quarter → Date
  | .first => ⟨2025, 12, 17⟩
  | .second => ⟨2026, 3, 17⟩
  | .third => ⟨2026, 6, 16⟩
  | .fourth => ⟨2026, 9, 16⟩

theorem due_spec (q : Quarter) : (due q).Valid ∧ (due q).addDays 15 = start q := by
  cases q <;> decide

/-- A body, a quarter of 2026, and the first day from which the plan can still be delivered. -/
structure Situation where
  /-- In the register of budget users (čl. 2 st. 1). -/
  budgetUser : Bool
  quarter : Quarter
  /-- The day on which the user stands, with the plan not delivered on any earlier day. -/
  day : Date

/-- Čl. 12 st. 1 with čl. 1, 2 and 65 (quoted above).

Conditions encoded: a budget user; a quarter of the fiscal year 2026 (the situation type); the law is in force. Conduct: the day on which the
plan is delivered. Compliant: not later than 15 days before the quarter begins; and a plan not delivered before the user's present day is
delivered on that day or later. -/
def plan : Norm Situation Date :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
        act := "Zakon o izvršavanju Proračuna Županije Zapadnohercegovačke za 2026. godinu",
        gazette := "Narodne novine Županije Zapadnohercegovačke 28/25, 14/26", article := "čl. 12 st. 1" }
    enacted := 20251223
    scope := fun s => s.budgetUser = true ∧ inForce ≤ s.day
    deontic := .duty fun s d => d.Valid ∧ d ≤ due s.quarter ∧ s.day ≤ d }

/-- A budget user on 23 December 2025, the first day of the duty, that has not delivered its plan for the first quarter. -/
def witness : Situation := { budgetUser := true, quarter := .first, day := ⟨2025, 12, 23⟩ }

/-- The plan was due on 17 December 2025; nothing done on or after 23 December meets that. -/
theorem defect : ImpossibleDuty plan := by
  refine (impossibleDuty_iff (n := plan) rfl).2 ⟨witness, Norm.applies_of_no_exceptions rfl ⟨rfl, ?_⟩, ?_⟩
  · show inForce ≤ (⟨2025, 12, 23⟩ : Date)
    decide
  · intro d ⟨_, h1, h2⟩
    have h1 : d.key ≤ 20251217 := h1
    have h2 : 20251223 ≤ d.key := h2
    omega

/-- So it is for every user on every day the law is in force, since the time limit had passed when the duty arose. -/
theorem first_quarter_always (s : Situation) (hq : s.quarter = .first) (h : inForce ≤ s.day) (d : Date) :
    ¬ (d.Valid ∧ d ≤ due s.quarter ∧ s.day ≤ d) := by
  intro ⟨_, h1, h2⟩
  rw [hq] at h1
  have h0 : 20251223 ≤ s.day.key := h
  have h1 : d.key ≤ 20251217 := h1
  have h2 : s.day.key ≤ d.key := h2
  omega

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

end BihLaw.Findings.Bih1536
