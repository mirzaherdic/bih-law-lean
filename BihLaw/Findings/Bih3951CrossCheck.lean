import BihLaw.Defects

/-!
# BIH-3951, cross-check (MH-2643): pre-emption at the price reached at a third hearing that is never held

Written from the articles, before the first module was opened. Закон о извршном поступку, Službeni glasnik Republike Srpske 59/03 with the
amendments to 119/26 (no official consolidated text; the amendments are applied in `corpus/`).

* Čl. 89 st. 6: 'Уколико нема носилаца права прече куповине из члана 83. став 1. овог закона, лице које по одредбама члана 98. овог закона има
  право првенственог намирења из продајне цијене стиче право прече куповине по цијени постигнутој на трећем рочишту.'
* Čl. 89 st. 3: 'Ако се непокретност не прода на првом, суд ће заказати друго рочиште у року од 30 дана. Суд ће заказати рочиште у истом року и у
  случају да три понуђача са највишом понудом на првом рочишту нису уплатила продајну цијену …' Čl. 87 st. 2: no bidder at the first, a second.
* Čl. 95 st. 1: 'Суд ће обуставити извршење ако се непокретност није могла продати ни на другом рочишту.' (67/13; before it 'трећем'.)
* Čl. 89 st. 5, on the third hearing, was deleted by 57/12.

**Which hearing.** The act numbers the hearings by what may be sold there: at the first not below a half (st. 2), at the second not below a third
(st. 4). A hearing put off (čl. 87 st. 3, 90 st. 1) is not held, and reaches no price. A new enforcement after the end (čl. 95 st. 3)
starts again with a first hearing.

**The weak point**: čl. 92 st. 3. When three bidders do not pay, the court may declare that the *first* hearing failed and hold a new one. Čl. 89 st. 3
shows that the new one is the second. If it were another first, a third date could come about; by its place in the act it would still
be the second hearing (`dead_even_if_repeated`), and only a count of dates makes the rule live (`live_if_dates_counted`).
-/

namespace BihLaw.Findings.Bih3951CrossCheck

/-- How a hearing that was held ended. -/
inductive Outcome where
  /-- Sold and paid. -/
  | sold
  /-- Not sold (no bidder, or no bid at the least price). -/
  | unsold
  /-- Sold, but none of the three best bidders paid (čl. 92 st. 3). -/
  | unpaid
  deriving DecidableEq

/-- Which hearing the act has follow hearing `n` with this outcome; none when the sale ends or the enforcement is discontinued. -/
abbrev Schedule := Nat → Outcome → Option Nat

/-- The act today: after the first hearing, unsold or unpaid, the second (čl. 87 st. 2, 89 st. 3). After the second nothing (čl. 95 st. 1); čl. 92 st. 3
gives a new hearing for a failed first one only. -/
def today : Schedule
  | 1, .unsold => some 2
  | 1, .unpaid => some 2
  | _, _ => none

/-- The hearings that can be held under a schedule. -/
inductive Held (f : Schedule) : Nat → Prop where
  | first : Held f 1
  | next {n m : Nat} {o : Outcome} : Held f n → f n o = some m → Held f m

theorem held_today {n : Nat} (h : Held today n) : n = 1 ∨ n = 2 := by
  induction h with
  | first => exact Or.inl rfl
  | @next n m o _ hf ih =>
    rcases ih with rfl | rfl <;> cases o <;> simp [today] at hf <;> exact Or.inr hf.symm

/-- A sale of real property by auction in enforcement. -/
structure Case where
  /-- Someone has a registered legal or contractual right of pre-emption (čl. 83 st. 1). -/
  registeredPreemption : Bool
  /-- The person has a right to be paid first from the price under čl. 98. -/
  paidFirst : Bool
  /-- The hearing at which the price was reached. -/
  hearing : Nat
  price : Nat

def source : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о извршном поступку"
    gazette := "Službeni glasnik Republike Srpske 59/03, 85/03, 64/05, 118/07, 29/10, 57/12, 67/13, 98/14, 5/17 (odluka Ustavnog suda), 66/18, 119/26"
    article := "čl. 89 st. 6" }

/-- Čl. 89 st. 6, given the hearings the act provides for. Conditions: no holder of a right of čl. 83 st. 1; a person paid first under čl. 98; a price
reached at the hearing with the number `third`, which was held. Content: that person may buy at that price. -/
def preemption (f : Schedule) (third : Nat) : Norm Case Nat :=
  { source := source
    enacted := 20030801
    scope := fun s => s.registeredPreemption = false ∧ s.paidFirst = true ∧ s.hearing = third ∧ Held f s.hearing
    deontic := .permission fun s km => km = s.price }

/-- **BIH-3951.** No sale meets the conditions: the act has no third hearing at which a price could be reached. -/
theorem defect : DeadRule (preemption today 3) := by
  intro s ⟨_, _, h3, hh⟩
  rcases held_today hh with h | h <;> omega

/-- The act before 57/12, with a third hearing after an unsuccessful second. -/
def before2012 : Schedule
  | 2, .unsold => some 3
  | n, o => today n o

/-- Control: with the deleted hearing the rule lives. So the deletion alone kills it. -/
theorem live_before_2012 : ¬ DeadRule (preemption before2012 3) :=
  not_deadRule_of_scope (s := ⟨false, true, 3, 100000⟩)
    ⟨rfl, rfl, rfl, .next (n := 2) (o := .unsold) (.next (n := 1) (o := .unsold) .first rfl) rfl⟩

/-- Control: with 'другом' for 'трећем', the change 67/13 made in čl. 95 st. 1, the rule lives. -/
theorem live_if_second : ¬ DeadRule (preemption today 2) :=
  not_deadRule_of_scope (s := ⟨false, true, 2, 100000⟩) ⟨rfl, rfl, rfl, .next (n := 1) (o := .unsold) .first rfl⟩

/-- Reading not taken: after a sale that was not paid the same hearing is held again, the first or the second. -/
def repeated : Schedule
  | 1, .unsold => some 2
  | 1, .unpaid => some 1
  | 2, .unpaid => some 2
  | _, _ => none

/-- Control: on that reading too no hearing is the third of the act. -/
theorem dead_even_if_repeated : DeadRule (preemption repeated 3) := by
  have key : ∀ n, Held repeated n → n = 1 ∨ n = 2 := by
    intro n h
    induction h with
    | first => exact Or.inl rfl
    | @next n m o _ hf ih =>
      rcases ih with rfl | rfl <;> cases o <;> simp [repeated] at hf <;> omega
  intro s ⟨_, _, h3, hh⟩
  rcases key _ hh with h | h <;> omega

/-- Hearings with the number of dates held so far. -/
inductive Counted (f : Schedule) : Nat → Nat → Prop where
  | first : Counted f 1 1
  | next {n m k : Nat} {o : Outcome} : Counted f n k → f n o = some m → Counted f m (k + 1)

/-- Control, reading not taken: if hearings are repeated **and** 'third' counts dates, a third date can be held (first unpaid, first again unsold,
second). -/
theorem live_if_dates_counted : ∃ n, Counted repeated n 3 :=
  ⟨2, .next (n := 1) (o := .unsold) (.next (n := 1) (o := .unpaid) .first rfl) rfl⟩

/-- Control: counting dates alone, with the schedule of the act, gives no third. -/
theorem dead_if_only_counted (n : Nat) : ¬ Counted today n 3 := by
  have key : ∀ n k, Counted today n k → n = k ∧ k ≤ 2 := by
    intro n k h
    induction h with
    | first => omega
    | @next n m k o _ hf ih =>
      obtain ⟨rfl, hk⟩ := ih
      match n, o, hf with
      | 1, .unsold, hf => simp [today] at hf; omega
      | 1, .unpaid, hf => simp [today] at hf; omega
  intro h
  have := (key n 3 h).2
  omega

end BihLaw.Findings.Bih3951CrossCheck
