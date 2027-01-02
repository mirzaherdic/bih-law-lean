import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3239: meal allowance of a police officer of Srednjobosanski kanton: 1% of the average net pay last published before the Budget (SBK police pay law čl. 24 st. 2) vs 1% of the latest published one (SBK decree on police allowances čl. 14 st. 1)

Zakon o plaćama i naknadama policijskih službenika Srednjobosanskog kantona (Službene novine Srednjobosanskog kantona 11/11, 5/14, 6/19, 8/26) and
Uredba o načinu ostvarivanja prava na naknade i dodatke na platu policijskih službenika Srednjobosanskog kantona (13/26). Formalized in MH-2238.

The texts.
* Law čl. 24 st. 1: 'Policijski službenik ima pravo na naknadu za obrok za vrijeme rada samo za dane prisustva na poslu.' St. 2: '… u iznosu od 1%
  prosječne netoplaće u Federaciji, prema posljednjem objavljenom statističkom podatku prije donošenja Budžeta Kantona.' The last four words were added by
  6/19 čl. 7 (in force 24. 5. 2019). St. 3: no allowance for absence on any ground.
* Law čl. 34: čl. 24 and 25 apply from the month after the signing of the changes to the collective agreement of federal servants that regulate these
  allowances. Written as an exception until then, as in BIH-2497; the signing was not looked up. The decree, which cites the law with 8/26, pays the allowance.
* Decree čl. 14 st. 1: '… samo za dane prisustva na poslu, u iznosu od 1 % prosječne neto plate u Federaciji, prema posljednjem objavljenom statističkom
  podatku.'

Readings the proof rests on. All are inferences; the other reading of each is a control.
* The decree's figure is the latest one at the time of payment. Its words are complete, are those the decree uses for other allowances (čl. 7 st. 1, 11
  st. 1), and where it means a time before the Budget it says so (čl. 13 st. 7). Read with the law it carries out, as the law's figure, nothing collides
  (`no_collision_if_read_with_law`).
* The law fixes the amount: 'u iznosu od 1%', no minimum. As a minimum it would leave room for a higher average (`no_collision_if_minimum`).
* Čl. 31, which orders a decree on the way of realising the allowances 'te o njihovu iznosu', does not let the decree replace an amount the law itself
  fixes; it has work where the law leaves the amount open (čl. 16, 20, 23) (`no_collision_if_amount_left_to_decree`).

What does not decide it. The law is above the decree, and no clause has the law give way.
-/

namespace BihLaw.Findings.Bih3239

open BihLaw

/-- One day of a police officer of the canton. An average is in whole KM, as the example has it, so 1% of it is the same number of fening. -/
structure Day where
  /-- the officer is present at work that day (law čl. 24 st. 1, 3; decree čl. 14 st. 1, 2) -/
  present : Bool
  /-- the average net pay in the Federation last published before the canton's Budget was adopted, in KM -/
  averageBeforeBudget : Nat
  /-- the average net pay in the Federation last published before the payment, in KM -/
  latestAverage : Nat
  /-- law čl. 24 does not apply yet (law čl. 34) -/
  notYetApplied : Bool
  /-- the budget of the canton has funds planned for it (law čl. 4 tač. c) -/
  funds : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o plaćama i naknadama policijskih službenika Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 11/11, 5/14, 6/19, 8/26", article }

def decreeSrc : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw,
    act := "Uredba o načinu ostvarivanja prava na naknade i dodatke na platu policijskih službenika Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 13/26", article := "čl. 14 st. 1" }

/-- Law čl. 34: before the month it names, čl. 24 does not apply. -/
def beforeApplication : Exception Day :=
  { source := lawSrc "čl. 34", holds := fun d => d.notYetApplied = true }

/-- Law čl. 24 st. 1 to 3 (quoted above). Conditions encoded: a day of presence at work; funds in the budget (čl. 4 tač. c). Exception: čl. 34. The
conduct is the amount paid for the day, in fening. Compliant: 1% of the average last published before the Budget. -/
def lawAmount : Norm Day Nat :=
  { source := lawSrc "čl. 24 st. 2", enacted := 20190524,
    scope := fun d => d.present = true ∧ d.funds = true,
    exceptions := [beforeApplication],
    deontic := .duty fun d paid => paid = d.averageBeforeBudget }

/-- Decree čl. 14 st. 1 and 2 (quoted above). Conditions encoded: a day of presence at work; funds in the budget, which the law asks for every
allowance. Compliant: 1% of the latest published average. -/
def decreeAmount : Norm Day Nat :=
  { source := decreeSrc, enacted := 20261030,
    scope := fun d => d.present = true ∧ d.funds = true,
    deontic := .duty fun d paid => paid = d.latestAverage }

/-- A working day in December 2026: 1.500 KM was the last average published before the Budget, 1.600 KM is the latest (example figures). -/
def december : Day :=
  { present := true, averageBeforeBudget := 1500, latestAverage := 1600, notYetApplied := false, funds := true }

/-- The witness in words: a police officer is at work on a day in December 2026. The average net pay last published before the Budget for 2026 was
1.500 KM; the latest published one is 1.600 KM. The law gives 15 KM for the day, the decree 16 KM, and one allowance is paid for a day. A bylaw against
its law, and no clause by which either gives way. -/
theorem conflict : GenuineConflict lawAmount decreeAmount :=
  ⟨december,
    ⟨⟨⟨rfl, rfl⟩, fun _ he h => by
        cases List.mem_singleton.1 he
        exact Bool.noConfusion h⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun _ h => absurd (h.1.symm.trans h.2) (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- While no new average has been published since the Budget, one payment honours both. -/
theorem no_collision_if_same_figure (d : Day) (h : d.averageBeforeBudget = d.latestAverage) : ¬ Collide lawAmount decreeAmount d :=
  fun hc => hc.2.2 d.averageBeforeBudget ⟨rfl, h⟩

/-- The decree read with the law: its 'posljednji objavljeni' is the figure the law names. -/
def decreeReadWithLaw : Norm Day Nat :=
  { decreeAmount with deontic := .duty fun d paid => paid = d.averageBeforeBudget }

theorem no_collision_if_read_with_law (d : Day) : ¬ Collide lawAmount decreeReadWithLaw d :=
  fun hc => hc.2.2 d.averageBeforeBudget ⟨rfl, rfl⟩

/-- The law read as naming a minimum. -/
def lawMinimum : Norm Day Nat :=
  { lawAmount with deontic := .duty fun d paid => d.averageBeforeBudget ≤ paid }

theorem no_collision_if_minimum (d : Day) (h : d.averageBeforeBudget ≤ d.latestAverage) : ¬ Collide lawMinimum decreeAmount d :=
  fun hc => hc.2.2 d.latestAverage ⟨h, rfl⟩

/-- Čl. 31 read as leaving every amount to the decree, also one the law fixes. -/
def amountLeftToDecree : Exception Day :=
  { source := lawSrc "čl. 31", holds := decreeAmount.scope }

theorem no_collision_if_amount_left_to_decree (d : Day) :
    ¬ Collide { lawAmount with exceptions := [beforeApplication, amountLeftToDecree] } decreeAmount d :=
  fun hc => hc.1.2 amountLeftToDecree (List.mem_cons_of_mem _ (List.mem_singleton.2 rfl)) hc.2.1.1

end BihLaw.Findings.Bih3239
