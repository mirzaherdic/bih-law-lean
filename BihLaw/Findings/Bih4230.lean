import BihLaw.Patterns.HouseRules

/-!
# BIH-4230: pay of a prisoner during the annual rest: that of the last three months (house rules of the prison in Sarajevo čl. 61 st. 5) vs what they would have earned by working (FBiH law on the execution of sanctions čl. 79 st. 2 with Zakon o radu čl. 52 st. 3)

Formalized in MH-3682.

**The law**, čl. 79 st. 2: 'Naknada za odmor osuđenim osobama utvrđuje se po propisima o radnim odnosima.' Those are the rules on workers in
enterprises (čl. 66). Zakon o radu čl. 52 st. 3: 'Radnik za vrijeme korištenja godišnjeg odmora ima pravo na naknadu plaće , u visini plaće koju
bi ostvario da je radio.' For a prisoner the 'plaća' is the 'naknada za rad' of čl. 72 (an inference: čl. 79 st. 2 takes over how the pay is
worked out, and a prisoner earns nothing else by working).

**The house rules**, čl. 61 st. 5: 'Za vrijeme godišnjeg odmora osuđene osobe primaju naknadu u visini naknade za rad, koje su primale u posljednja
tri mjeseca.' Read as the average of the three months.

**The doubts.**
* *Other 'propisi o radnim odnosima'* (collective agreements, work rulebooks) may take an average as the base. Čl. 52 st. 3 fixes the amount and
  leaves them no such choice. `no_collision_if_average_is_a_labour_rule` is the other reading.
* *Both as minimums*: then the higher amount would honour both (`no_collision_if_both_minimums`). 'U visini' names an amount, in both.
* *Narrow*: with unchanged pay the amounts are equal (`no_collision_if_pay_unchanged`).
-/

namespace BihLaw.Findings.Bih4230

open BihLaw BihLaw.Patterns.HouseRules

/-- A prisoner on the annual rest; for simplicity the rest lasts one month of work. Amounts in fening. -/
structure Rest where
  /-- the pay received in each of the last three months -/
  month1 : Nat
  month2 : Nat
  month3 : Nat
  /-- what the prisoner would have earned by working during the rest -/
  wouldEarn : Nat
  deriving Repr

def Rest.lastThree (s : Rest) : Nat := s.month1 + s.month2 + s.month3

/-- Čl. 79 st. 2 with Zakon o radu čl. 52 st. 3 (quoted above), for every prisoner on the rest. Compliant: paying what work would have brought. -/
def asIfWorking : Norm Rest Nat :=
  { source := executionLaw "čl. 79 st. 2"
    scope := fun _ => True
    deontic := .duty fun s paid => paid = s.wouldEarn }

/-- Čl. 61 st. 5 (quoted above), for every prisoner on the rest. Compliant: paying a third of what the last three months brought. -/
def lastThreeMonths : Norm Rest Nat :=
  { source := sarajevo "čl. 61 st. 5"
    scope := fun _ => True
    deontic := .duty fun s paid => 3 * paid = s.lastThree }

/-- Witness: 200 KM a month, then work paid 320 KM from the middle of the third month (260 KM for that month), and the rest two weeks later. -/
def witness : Rest := { month1 := 20000, month2 := 20000, month3 := 26000, wouldEarn := 32000 }

/-- The two amounts differ whenever a third of the last three months is not what work would bring now. -/
theorem collide_of_ne (s : Rest) (h : 3 * s.wouldEarn ≠ s.lastThree) : Collide asIfWorking lastThreeMonths s := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro paid hp
  have h1 : paid = s.wouldEarn := hp.1
  have h2 : 3 * paid = s.lastThree := hp.2
  rw [h1] at h2
  exact h h2

theorem collide : Collide asIfWorking lastThreeMonths witness := collide_of_ne witness (by decide)

/-- A prisoner moved to better paid work two weeks before the rest. By the labour law the pay for the rest is the 320 KM that work would have
brought; by the house rules it is the 220 KM a month of the last three months. -/
theorem conflict : GenuineConflict asIfWorking lastThreeMonths :=
  genuine collide rfl rfl (fun h => h) (fun h => h)

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails asIfWorking lastThreeMonths witness :=
  Patterns.HouseRules.law_prevails collide rfl rfl rfl (fun h => h) (fun h => h)

/-- The reading not taken: the labour rules also accept the average of the last three months. -/
def labourRulesIfAverage : Norm Rest Nat :=
  { asIfWorking with deontic := .duty fun s paid => paid = s.wouldEarn ∨ 3 * paid = s.lastThree }

/-- Control: on that reading the average, where it is a whole number of fening, honours both. -/
theorem no_collision_if_average_is_a_labour_rule (s : Rest) (avg : Nat) (h : 3 * avg = s.lastThree) :
    ¬ Collide labourRulesIfAverage lastThreeMonths s :=
  fun hc => hc.2.2 avg ⟨Or.inr h, h⟩

/-- The reading not taken: both amounts are minimums. -/
def asIfWorkingMinimum : Norm Rest Nat :=
  { asIfWorking with deontic := .duty fun s paid => s.wouldEarn ≤ paid }

def lastThreeMonthsMinimum : Norm Rest Nat :=
  { lastThreeMonths with deontic := .duty fun s paid => s.lastThree ≤ 3 * paid }

/-- Control: on that reading a high enough amount honours both. -/
theorem no_collision_if_both_minimums : ¬ GenuineConflict asIfWorkingMinimum lastThreeMonthsMinimum := by
  intro ⟨s, h⟩
  refine h.1.2.2 (s.wouldEarn + s.lastThree) ⟨?_, ?_⟩
  · show s.wouldEarn ≤ s.wouldEarn + s.lastThree
    omega
  · show s.lastThree ≤ 3 * (s.wouldEarn + s.lastThree)
    omega

/-- Control: with unchanged pay one amount honours both. -/
theorem no_collision_if_pay_unchanged (s : Rest) (h : s.lastThree = 3 * s.wouldEarn) :
    ¬ Collide asIfWorking lastThreeMonths s :=
  fun hc => hc.2.2 s.wouldEarn ⟨rfl, h.symm⟩

end BihLaw.Findings.Bih4230
