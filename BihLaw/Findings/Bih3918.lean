import BihLaw.Defects

/-!
# BIH-3918: reduction of the capital below the minimum with a simultaneous increase: entry within 120 days, after the notices to creditors

Republika Srpska, Закон о привредним друштвима, Službeni glasnik Republike Srpske 127/08 to 45/25. Formalized in MH-2602. Result: **no impossible duty**.

* čl. 265 st. 3: the decisions 'ништаве су ако се повећање, односно смањење основног капитала не региструје најкасније у року од 120 дана од дана доношења. Овај рок не тече за
  вријеме док траје спор по тужби за побијање одлуке'.
* čl. 259 st. 1: the decision is published 'два пута … у размаку од 30 дана'. St. 2: creditors may ask for security 'у року од 90 дана од дана друге објаве'.
* čl. 261 st. 2: the reduction 'не може се регистровати прије испуњења захтјева повјерилаца из члана 259. овог закона'.
* čl. 259 st. 3: payments to shareholders are possible 'по истеку 90 дана од друге објаве … и након пружања обезбјеђења или подмирења'.
* Zakon o registraciji poslovnih subjekata u Republici Srpskoj (67/13, 15/16, 84/19, 1/26) čl. 48 st. 1 a: with the application goes proof that the decision and the call to creditors were published.

**Reading.** Čl. 261 st. 2 bars entry while a creditor's demand is unmet. It does not say that the 90 days must have run out. Where the law wants that it says so, two paragraphs earlier and for
payments only (čl. 259 st. 3), and it names there both the end of the 90 days and the satisfaction of the creditors. The registration law asks for proof of publication, not for the end of the
time. So a company can publish, meet the demands that have come and be entered in time (`not_impossible`). That the 90 days must run out first is an inference from the purpose of the
time; only on it is the duty impossible (`impossible_if_time_must_end`, `impossible_if_time_must_end_same_day`).

Days are counted from the decision (day 0).
-/

namespace BihLaw.Findings.Bih3918

open BihLaw

/-- An open joint-stock company that in the regular procedure decides to reduce its capital below the minimum and to raise it at the same time (čl. 265 st. 2). -/
structure Decision where
  /-- the days on which creditors ask for security (čl. 259 st. 2) -/
  demands : List Nat
  /-- days during which an action against the decision is pending: the time does not run -/
  suspended : Nat
  deriving Repr

structure Conduct where
  firstNotice : Nat
  registered : Nat
  /-- the day on which a demand made on the given day is met -/
  met : Nat → Nat

/-- The second notice, 30 days after the first (čl. 259 st. 1). -/
def Conduct.secondNotice (c : Conduct) : Nat := c.firstNotice + 30

/-- Entry in time (čl. 265 st. 3), after both notices (čl. 259 st. 1; registration law čl. 48 st. 1 a), the first at the earliest on the day after the decision, and with every demand made by
then met (čl. 261 st. 2). -/
def InTime (s : Decision) (c : Conduct) : Prop :=
  1 ≤ c.firstNotice ∧ c.secondNotice ≤ c.registered ∧ c.registered ≤ 120 + s.suspended ∧
    ∀ d ∈ s.demands, d ≤ c.registered → d ≤ c.met d ∧ c.met d ≤ c.registered

/-- čl. 265 st. 3 (quoted above): the reduction and the increase are to be entered within 120 days, or the decisions are void. The situation type holds its conditions. -/
def enterWithin120 : Norm Decision Conduct :=
  { source := { jurisdiction := .rs, rank := .law, act := "Закон о привредним друштвима",
                gazette := "Službeni glasnik Republike Srpske 127/08, 58/09, 100/11, 67/13, 100/17, 82/19, 17/23, 45/25", article := "čl. 265 st. 3" }
    enacted := 20090108
    scope := fun _ => True
    deontic := .duty InTime }

/-- **No impossible duty.** Notices on days 1 and 31, each demand met on the day it comes, entry on day 31 or on any later day up to 120. -/
theorem not_impossible : ¬ ImpossibleDuty enterWithin120 :=
  not_impossibleDuty_of_meetable (n := enterWithin120) rfl fun s _ =>
    ⟨⟨1, 31, id⟩, Nat.le_refl _, Nat.le_refl _, Nat.le_trans (by decide) (Nat.le_add_right 120 s.suspended),
      fun d _ h => ⟨Nat.le_refl d, h⟩⟩

/-- It is also not a matter of one early day: every day from 31 to 120 will do. -/
theorem any_day_from_31 (s : Decision) (r : Nat) (h1 : 31 ≤ r) (h2 : r ≤ 120) : InTime s ⟨1, r, id⟩ :=
  ⟨Nat.le_refl _, h1, Nat.le_trans h2 (Nat.le_add_right 120 _), fun d _ h => ⟨Nat.le_refl d, h⟩⟩

/-! ## The reading not taken -/

/-- čl. 261 st. 2 read as barring entry until the creditors' 90 days have run out. -/
def afterTheTime : Norm Decision Conduct :=
  { enterWithin120 with deontic := .duty fun s c => InTime s c ∧ c.secondNotice + 90 ≤ c.registered }

/-- Then day 121 is the first possible day and day 120 the last, unless an action stops the time. -/
theorem impossible_if_time_must_end : ImpossibleDuty afterTheTime := by
  refine (impossibleDuty_iff (n := afterTheTime) rfl).2 ⟨⟨[], 0⟩, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro c ⟨⟨h1, _, h3, _⟩, h4⟩
  have h3 : c.registered ≤ 120 := h3
  simp only [Conduct.secondNotice] at h4
  omega

/-- The same when the first notice may appear on the day of the decision, since the last of the 90 days must have passed. -/
theorem impossible_if_time_must_end_same_day (c : Conduct) : ¬ (c.registered ≤ 120 ∧ c.secondNotice + 90 < c.registered) := by
  simp only [Conduct.secondNotice]
  omega

end BihLaw.Findings.Bih3918
