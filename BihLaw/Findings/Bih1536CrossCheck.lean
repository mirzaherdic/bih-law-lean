import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-1536, cross-check (MH-1418)

Second formalization, written without reading `BihLaw.Findings.Bih1536` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-1418 and the text in
`corpus/canton-zapadnohercegovacki/zakon-o-izvrsavanju-proracuna-zupanije-zapadnohercegovacke-za-2026-godinu/`
(28/25 with 14/26 applied by the project; 14/26 leaves čl. 12 and čl. 65 as they were).

**The texts.**

* čl. 12 st. 1: "Proračunski korisnici su dužni Ministarstvu financija dostavljati tromjesečne financijske planove za
  izvršenje Proračuna 15 dana prije početka tromjesečja. Tromjesečni planovi su okvirni planovi."
* čl. 1: 'Proračun' is the "Proračun Županije Zapadnohercegovačke za 2026. godinu"; čl. 5 st. 1: the budget year is the
  calendar year. So the quarters begin on 1 January, 1 April, 1 July and 1 October 2026, and the first is among them.
* čl. 2 st. 1: 'proračunski korisnici' are the bodies in the canton's register of budget users.
* čl. 65: "Ovaj Zakon stupa na snagu narednog dana od dana objavljivanja u ''Narodnim novinama Županije
  Zapadnohercegovačke'', a primjenjivat će se na fiskalnu 2026. godinu." Published on 22 December 2025, the day the
  Assembly adopted it: in force on 23 December 2025.

**Exceptions looked for.** None: čl. 12 st. 3 (the Ministry sets the plan of a user that is late) is for the monthly
plan only; čl. 11 st. 1 (plans under the Ministry's instructions) and čl. 51 of the Zakon o proračunima u Županiji
Zapadnohercegovačkoj (30/20, 41/23, 12/25, 8/26) set no other day; no transitional provision treats the first quarter.

**What complying means.** Delivering the plan at least 15 days before the quarter begins. A user that has not delivered
it by a day can deliver it only on that day or later.
-/

namespace BihLaw.Findings.Bih1536CrossCheck

open BihLaw

/-- 28/25 is of 22 December 2025, the day the law was adopted. -/
def published : Date := ⟨2025, 12, 22⟩

/-- čl. 65: "narednog dana od dana objavljivanja". -/
def inForce : Date := published.addDays 1

theorem inForce_eq : inForce = ⟨2025, 12, 23⟩ := by decide

/-- The quarters of the fiscal year 2026 (čl. 1, čl. 5 st. 1, čl. 65). -/
inductive Quarter where
  | first | second | third | fourth

/-- "početak tromjesečja" -/
def Quarter.start : Quarter → Date
  | .first => ⟨2026, 1, 1⟩
  | .second => ⟨2026, 4, 1⟩
  | .third => ⟨2026, 7, 1⟩
  | .fourth => ⟨2026, 10, 1⟩

/-- The last day "15 dana prije početka tromjesečja". -/
def Quarter.due : Quarter → Date
  | .first => ⟨2025, 12, 17⟩
  | .second => ⟨2026, 3, 17⟩
  | .third => ⟨2026, 6, 16⟩
  | .fourth => ⟨2026, 9, 16⟩

/-- Each due day is 15 days before its quarter begins. -/
theorem due_is_15_days_before (q : Quarter) : q.due.addDays 15 = q.start := by
  cases q <;> decide

/-- A body on a day, and the plan of one quarter. -/
structure Situation where
  /-- "proračunski korisnik" (čl. 2 st. 1) -/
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

/-- čl. 12 st. 1. Conditions: a budget user; the law in force (čl. 65); a quarter of 2026 whose plan is not
delivered. -/
def planDuty : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law
        act := "Zakon o izvršavanju Proračuna Županije Zapadnohercegovačke za 2026. godinu"
        gazette := "Narodne novine Županije Zapadnohercegovačke 28/25, 14/26"
        article := "čl. 12 st. 1" }
    enacted := 20251223
    scope := fun s => s.budgetUser = true ∧ inForce ≤ s.today ∧ s.delivered = false
    deontic := .duty Compliant }

/-- A budget user on the first day of the law, with no plan delivered for the first quarter. -/
def witness : Situation :=
  { budgetUser := true, today := inForce, quarter := .first, delivered := false }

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

/-- On 23 December 2025, the first day the duty binds anybody, the plan for the quarter beginning on 1 January 2026 was
due on 17 December 2025: no delivery meets the time limit. -/
theorem defect : ImpossibleDuty planDuty :=
  ⟨witness, first_quarter_impossible witness ⟨rfl, Nat.le_refl _, rfl⟩ rfl⟩

/-- The defect is the first quarter's alone: on the law's first day the plans of the other quarters can still be
delivered in time. -/
theorem other_quarters_meetable (q : Quarter) (hq : q ≠ .first) :
    ∃ c, Compliant { witness with quarter := q } c := by
  refine ⟨⟨inForce⟩, Nat.le_refl _, ?_⟩
  cases q with
  | first => exact absurd rfl hq
  | second => decide
  | third => decide
  | fourth => decide

end BihLaw.Findings.Bih1536CrossCheck
