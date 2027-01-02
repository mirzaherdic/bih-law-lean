import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-2477, cross-check (MH-2293)

Second formalization, written and committed before `BihLaw.Findings.Bih2477` and the finding's explanation were opened
(docs/method/cross-check.md). Written from the claim in MH-2293 and the text in
`corpus/fbih/zakon-o-izvrsavanju-budzeta-federacije-bosne-i-hercegovine-za-2025-godinu/` (7/25).

**The texts.**

* čl. 8 st. 1: "Budžetski korisnici su dužni Ministarstvu finansija dostavljati tromjesečne operativne planove za
  izvršenje Budžeta 15 dana prije početka tromjesečja. Tromjesečni planovi su okvirni planovi."
* čl. 1: 'Budžet' is the "Budžet Federacije Bosne i Hercegovine za 2025. godinu". The budget year is the calendar year
  (Zakon o budžetima u Federaciji Bosne i Hercegovine čl. 7 st. 1), so the quarters begin on 1 January, 1 April, 1 July
  and 1 October 2025.
* čl. 51: "Ovaj Zakon stupa na snagu narednog dana od dana objavljivanja u "Službenim novinama Federacije BiH", a
  primjenjivat će se za fiskalnu 2025. godinu." Published on 31 January 2025 (meta.json): in force on 1 February 2025.

**Exceptions looked for.** None. čl. 8 st. 3 (the Ministry sets the plan of a user that is late) is for the monthly plan
only. čl. 7 st. 2 and čl. 53 st. 2 of the Zakon o budžetima ask for quarterly plans 'u skladu s instrukcijom Ministarstva
finansija' and set no other day; the instruction itself is made 'na osnovu usvojenog Budžeta' (čl. 7 st. 1). No
transitional provision treats the first quarter.

**What complying means.** Delivering the plan at least 15 days before the quarter begins. A user that has not delivered it
by a day can deliver it only on that day or later.

**Reading.** čl. 51 applies the law to the whole fiscal year, so the plan of each of its four quarters is asked for, the
first included. Read as asking only for plans whose day is still open when the law enters into force, the duty can be met
(`meetable_if_open_only`): no word of čl. 8 or 51 says so.
-/

namespace BihLaw.Findings.Bih2477CrossCheck

open BihLaw

/-- 7/25 is the issue of 31 January 2025. -/
def published : Date := ⟨2025, 1, 31⟩

/-- čl. 51: "narednog dana od dana objavljivanja". -/
def inForce : Date := published.addDays 1

theorem inForce_eq : inForce = ⟨2025, 2, 1⟩ := by decide

/-- The quarters of the fiscal year 2025 (čl. 1, čl. 51). -/
inductive Quarter where
  | first | second | third | fourth

/-- "početak tromjesečja" -/
def Quarter.start : Quarter → Date
  | .first => ⟨2025, 1, 1⟩
  | .second => ⟨2025, 4, 1⟩
  | .third => ⟨2025, 7, 1⟩
  | .fourth => ⟨2025, 10, 1⟩

/-- The last day "15 dana prije početka tromjesečja". -/
def Quarter.due : Quarter → Date
  | .first => ⟨2024, 12, 17⟩
  | .second => ⟨2025, 3, 17⟩
  | .third => ⟨2025, 6, 16⟩
  | .fourth => ⟨2025, 9, 16⟩

/-- Each due day is 15 days before its quarter begins. -/
theorem due_is_15_days_before (q : Quarter) : q.due.addDays 15 = q.start := by
  cases q <;> decide

/-- A body on a day, and the plan of one quarter. -/
structure Situation where
  /-- "budžetski korisnik" of the Federation -/
  budgetUser : Bool
  today : Date
  quarter : Quarter
  /-- the plan of the quarter has already been delivered to the Ministry of Finance -/
  delivered : Bool

/-- The day the user delivers the plan to the Ministry. -/
structure Conduct where
  deliveryDay : Date

/-- The plan, not delivered before `today`, is delivered by the due day of its quarter. -/
def Compliant (s : Situation) (c : Conduct) : Prop :=
  s.today ≤ c.deliveryDay ∧ c.deliveryDay ≤ s.quarter.due

/-- čl. 8 st. 1. Conditions: a budget user; the law in force (čl. 51); a quarter of 2025 whose plan is not delivered. -/
def planDuty : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .fbih, rank := .law
        act := "Zakon o izvršavanju Budžeta Federacije Bosne i Hercegovine za 2025. godinu"
        gazette := "Službene novine Federacije BiH 7/25"
        article := "čl. 8 st. 1" }
    enacted := 20250201
    scope := fun s => s.budgetUser = true ∧ inForce ≤ s.today ∧ s.delivered = false
    deontic := .duty Compliant }

/-- A budget user on the first day of the law, with no plan delivered for the first quarter. -/
def witness : Situation :=
  { budgetUser := true, today := inForce, quarter := .first, delivered := false }

/-- When the law entered into force the first quarter itself had begun, not only its due day passed. -/
theorem quarter_had_begun : Quarter.first.start < inForce := by decide

/-- The first quarter's plan is impossible in every situation the duty governs, not only in the witness. -/
theorem first_quarter_impossible (s : Situation) (hs : planDuty.scope s) (hq : s.quarter = .first) :
    ImpossibleDutyAt planDuty s := by
  refine ⟨⟨hs, fun _ h => by cases h⟩, ?_⟩
  intro c ⟨h1, h2⟩
  have h0 := hs.2.1
  have hd : Quarter.first.due < inForce := by decide
  rw [hq] at h2
  rw [Date.le_def] at h0 h1 h2
  rw [Date.lt_def] at hd
  omega

/-- On 1 February 2025, the first day the duty binds anybody, the plan for the quarter that began on 1 January 2025 had been due on
17 December 2024: no delivery meets the time limit. -/
theorem defect : ImpossibleDuty planDuty :=
  ⟨witness, first_quarter_impossible witness ⟨rfl, Nat.le_refl _, rfl⟩ rfl⟩

/-- The defect is the first quarter's alone: on the law's first day the other plans can still be delivered in time. -/
theorem other_quarters_meetable (q : Quarter) (hq : q ≠ .first) :
    ∃ c, Compliant { witness with quarter := q } c := by
  refine ⟨⟨inForce⟩, Nat.le_refl _, ?_⟩
  cases q with
  | first => exact absurd rfl hq
  | second => decide
  | third => decide
  | fourth => decide

/-- The reading not taken: the duty reaches only a plan whose due day has not passed on the day it is looked at. -/
def openOnly : Norm Situation Conduct :=
  { planDuty with scope := fun s => planDuty.scope s ∧ s.today ≤ s.quarter.due }

/-- Control: on that reading the duty can always be met. -/
theorem meetable_if_open_only : ¬ ImpossibleDuty openOnly :=
  not_impossibleDuty_of_meetable (compliant := Compliant) rfl
    fun s h => ⟨⟨s.today⟩, Nat.le_refl _, h.1.2⟩

end BihLaw.Findings.Bih2477CrossCheck
