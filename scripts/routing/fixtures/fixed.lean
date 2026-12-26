/-! A routing exercise (MH-2329), not a finding. The definitions restate existing norms:
FBiH Zakon o radu čl. 111 st. 1-3, state Zakon o PDV-u čl. 5 st. 2 tač. 2 and st. 3, state Zakon o zabrani
diskriminacije čl. 13 st. 4. -/
namespace RoutingExercise

/-- Severance within the statutory minimum (a third of the average salary per completed year) and maximum (six salaries). -/
def Severance (years salary amount : Nat) : Prop :=
  2 ≤ years ∧ years * salary ≤ 3 * amount ∧ amount ≤ 6 * salary

/-- After more than 18 years the minimum exceeds the maximum. -/
theorem no_amount_after_18 (years salary amount : Nat) (paid : 0 < salary) (long : 18 < years) :
    ¬ Severance years salary amount := sorry

/-- Up to 18 years some amount fits. -/
theorem amount_up_to_18 (years salary : Nat) (enough : 2 ≤ years) (short : years ≤ 18) :
    ∃ amount, Severance years salary amount := sorry

/-- A gift of small value (at most 20 KM, in fening), occasional and not to the same persons, is no supply. -/
def ExemptGift (fening : Nat) (occasional samePersons : Bool) : Prop :=
  fening ≤ 2000 ∧ occasional = true ∧ samePersons = false

theorem repeated_gift_not_exempt (fening : Nat) (occasional : Bool) : ¬ ExemptGift fening occasional true := sorry

/-- Days in which the action may be brought: three years from knowledge, at most five from the violation. -/
def InTime (violation knowledge filed : Nat) : Prop :=
  filed ≤ knowledge + 3 * 365 ∧ filed ≤ violation + 5 * 365

theorem late_knowledge (violation knowledge filed : Nat) (late : violation + 2 * 365 ≤ knowledge) :
    InTime violation knowledge filed ↔ filed ≤ violation + 5 * 365 := sorry

end RoutingExercise
