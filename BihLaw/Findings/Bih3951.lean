import BihLaw.Defects

/-!
# BIH-3951: a creditor with priority buys the property 'at the price reached at the third hearing' (RS Zakon o izvršnom postupku čl. 89 st. 6), and there is no third hearing (čl. 95 st. 1)

Formalized in MH-2642. This module also holds the source of the law ("ZIP") that `Bih3952` to `Bih3955` use.

* čl. 89 st. 6: 'Уколико нема носилаца права прече куповине из члана 83. став 1. овог закона, лице које по одредбама члана 98. овог закона има право првенственог намирења из продајне цијене стиче право прече куповине по цијени постигнутој на трећем рочишту.'
* The hearings. čl. 87 st. 2 (no bidder at the first: 'суд ће заказати друго рочиште'); čl. 89 st. 2 (the first, lowest price one half), st. 3 'Ако се непокретност не прода на првом, суд ће заказати друго рочиште у року од 30 дана', st. 4 (the second, one third).
* čl. 95 st. 1: 'Суд ће обуставити извршење ако се непокретност није могла продати ни на другом рочишту.'
* How it came about: 57/12 čl. 14 deleted čl. 89 st. 5; 67/13 čl. 9 changed 'трећем' to 'другом' in čl. 95 st. 1. St. 6 was left as it was.

**Hearings put off or held again.**
* A hearing put off (čl. 87 st. 3, čl. 90 st. 1) is not held, so no price is reached at it, and the later one is the same hearing. It adds nothing.
* Where the three best bidders do not pay, the court may declare 'да прво рочиште није успјело и заказати ново рочиште' (čl. 92 st. 3; čl. 89 st. 3, second sentence, says 'рочиште', not 'друго рочиште'). If the new one is the second, there is no third in any count
  (`no_third_in_time_if_new_is_second`). If it is the first held again, the second comes third in time.

**The reading.** 'Треће рочиште' is a hearing by its place in the act (first, second), not by a count of dates: the act names hearings so everywhere, and ties to the name the lowest price and what follows a failure. An inference. **Not taken**: the count of dates. It gives the rule a case
only together with the reading of čl. 92 st. 3 as a repeated first hearing (`live_if_counted_in_time_and_first_repeated`). That 'трећем' is a slip for 'другом' is likely, but the text does not say it.
-/

namespace BihLaw.Findings.Bih3951

open BihLaw

/-- The RS law on enforcement procedure, as consolidated in `corpus/`. -/
def zip (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о извршном поступку",
    gazette := "Službeni glasnik Republike Srpske 59/03, 85/03, 64/05, 118/07, 29/10, 57/12, 67/13, 98/14, 5/17 (odluka Ustavnog suda), 66/18, 119/26", article }

/-- How a hearing that was held ended without a sale. -/
inductive Failure where
  /-- no bidder, or no admissible bid (čl. 87 st. 2, 89 st. 3) -/
  | unsold
  /-- none of the three best bidders paid (čl. 92 st. 3) -/
  | unpaid
  deriving DecidableEq, Repr

/-- A hearing that is held: its place in the act (1 first, 2 second, …) and its number in time. -/
structure Hearing where
  place : Nat
  inTime : Nat
  deriving DecidableEq, Repr

/-- Which hearing the law has after a failed one, by its place; none: the enforcement is discontinued. -/
abbrev Next := Nat → Failure → Option Nat

/-- The hearings that can be held in one enforcement. -/
inductive Held (next : Next) : Hearing → Prop where
  | first : Held next ⟨1, 1⟩
  | after {h : Hearing} (f : Failure) {p : Nat} : Held next h → next h.place f = some p → Held next ⟨p, h.inTime + 1⟩

/-- The law as it stands: after a failed first hearing the second (čl. 87 st. 2, 89 st. 3, 92 st. 3); after a failed second none (čl. 95 st. 1). -/
def current : Next
  | 1, _ => some 2
  | _, _ => none

/-- As `current`, but the hearing after non-payment is the first held again. -/
def firstRepeated : Next
  | 1, .unsold => some 2
  | 1, .unpaid => some 1
  | _, _ => none

/-- The law of 2003: a third hearing after a failed second (čl. 89 st. 5, čl. 95 st. 1, before 57/12 and 67/13). -/
def of2003 : Next
  | 1, _ => some 2
  | 2, _ => some 3
  | _, _ => none

/-- A creditor who wants to buy the property at a price bid at a hearing. -/
structure Buyer where
  /-- somebody has a statutory or registered right of pre-emption (čl. 83 st. 1) -/
  registeredHolder : Bool
  /-- the creditor has a right to be satisfied with priority (čl. 98) -/
  priority : Bool
  /-- the hearing at which the price was reached -/
  hearing : Hearing
  deriving Repr

/-- Čl. 89 st. 6 (quoted above), given the law's hearings and what makes a hearing the third. Conditions: no holder of a right under čl. 83 st. 1; priority under čl. 98; the price was reached at a third hearing that was held. The conduct is whether the creditor buys at that price. -/
def preemption (next : Next) (third : Hearing → Prop) : Norm Buyer Bool :=
  { source := zip "čl. 89 st. 6"
    enacted := 20030801
    scope := fun s => s.registeredHolder = false ∧ s.priority = true ∧ Held next s.hearing ∧ third s.hearing
    deontic := .permission fun _ buys => buys = true }

/-- The third by its place in the act. -/
def byPlace (h : Hearing) : Prop := h.place = 3

/-- The third by date. -/
def byTime (h : Hearing) : Prop := h.inTime = 3

/-- Every hearing the law allows is the first, or the second held right after it. -/
theorem held_current {h : Hearing} (hh : Held current h) : h = ⟨1, 1⟩ ∨ h = ⟨2, 2⟩ := by
  induction hh with
  | first => exact .inl rfl
  | after f _ hn ih =>
    rcases ih with rfl | rfl
    · cases hn; exact .inr rfl
    · cases hn

/-- The act no longer has a third hearing, so the right of čl. 89 st. 6 never arises. -/
theorem defect : DeadRule (preemption current byPlace) := by
  rintro s ⟨_, _, hh, ht⟩
  rcases held_current hh with h | h <;> rw [h] at ht <;> exact absurd (show (_ : Nat) = 3 from ht) (by decide)

/-! ## Controls -/

/-- If the hearing after non-payment is the second, counting by date changes nothing. -/
theorem no_third_in_time_if_new_is_second : DeadRule (preemption current byTime) := by
  rintro s ⟨_, _, hh, ht⟩
  rcases held_current hh with h | h <;> rw [h] at ht <;> exact absurd (show (_ : Nat) = 3 from ht) (by decide)

/-- If the first hearing is held again but hearings go by their place, the rule is dead too. -/
theorem dead_by_place_if_first_repeated : DeadRule (preemption firstRepeated byPlace) := by
  have key : ∀ {h : Hearing}, Held firstRepeated h → h.place = 1 ∨ h.place = 2 := by
    intro h hh
    induction hh with
    | first => exact .inl rfl
    | after f _ hn ih =>
      rcases ih with e | e <;> rw [e] at hn <;> cases f <;> cases hn
      · exact .inr rfl
      · exact .inl rfl
  rintro s ⟨_, _, hh, ht⟩
  rcases key hh with h | h <;> exact absurd (h.symm.trans ht) (by decide)

/-- Not taken: hearings counted by date, and the first held again after non-payment. First, first again, second: the second is the third in time. -/
theorem live_if_counted_in_time_and_first_repeated : ¬ DeadRule (preemption firstRepeated byTime) :=
  not_deadRule_of_scope (s := ⟨false, true, ⟨2, 3⟩⟩)
    ⟨rfl, rfl, .after (h := ⟨1, 2⟩) .unsold (.after (h := ⟨1, 1⟩) .unpaid .first rfl) rfl, rfl⟩

/-- Before 57/12 and 67/13 the rule had its case. -/
theorem live_in_2003 : ¬ DeadRule (preemption of2003 byPlace) :=
  not_deadRule_of_scope (s := ⟨false, true, ⟨3, 3⟩⟩)
    ⟨rfl, rfl, .after (h := ⟨2, 2⟩) .unsold (.after (h := ⟨1, 1⟩) .unsold .first rfl) rfl, rfl⟩

end BihLaw.Findings.Bih3951
