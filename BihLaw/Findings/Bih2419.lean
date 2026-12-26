import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2419: seniority increase of a Bosansko-podrinjski police officer: 0,6 % for each completed year (decree čl. 13 st. 4) vs 0,5 % (police officials law čl. 98 st. 3)

Formalized in MH-1833.

Uredba o plaćama, naknadama i platnoj listi policijskih službenika (Službene novine Bosansko-podrinjskog kantona Goražde 6/22, 16/23; "decree"):
* čl. 13 st. 4: 'Plaća policijskog službenika iz stava (1) ovog člana uvećava se za 0,6% za svaku navršenu godinu radnog staža, s tim da ukupno
  povećanje ne može biti veće od 20%.'
* čl. 13 st. 1: the salary is the basic salary of čl. 7 with the supplements, the one-off supplement for exceptional results among them.
* čl. 32: in force on the day after publication (15. 7. 2022), applied from 1. 6. 2022.

Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde (13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21; "ZPS"):
* čl. 98 st. 3: 'Plaća policijskog službenika iz stava (2) ovog člana uvećava se za 0,5% za svaku navršenu godinu radnog staža, s tim da ukupno
  povećanje ne može biti veće od 20%.'
* čl. 107 st. 1 leaves to another act the coefficients and the allowances of čl. 103 and 106; čl. 141 tač. f orders a decree 'o plaćama, naknadama i
  platnoj listi (član 107)'. Neither lets the Government set another rate for years of service.

**The law's rate is a figure, not a minimum.** Čl. 98 st. 3 says by how much the salary 'uvećava se' and has no 'najmanje'. The act writes a minimum
where it means one ('najmanje 15 godina', čl. 104 st. 2). `compatible_if_minimum` shows that the finding rests on this reading.

Modelling choices.
* Situation: a police officer of the canton whose salary is the basic salary alone. The two acts then increase the same salary; with the one-off
  supplement for results they would not (ZPS čl. 98 st. 2 does not list it). The years are 'navršena godina radnog staža' in both.
* Conduct: the increase paid, in basis points of that salary.
* The point by which the decree also multiplies (BIH-2423) is left out: it changes the sum, not the rate.
* The collective agreement (2/26, applied from 1. 2. 2026) is another norm (BIH-2441) and is left out.
-/

namespace BihLaw.Findings.Bih2419

open BihLaw BihLaw.Patterns

/-- A police officer of the Uprava policije, paid the basic salary with no supplement. -/
structure Officer where
  /-- 'navršena godina radnog staža' -/
  completedYears : Nat
  deriving Repr

/-- The total increase in basis points at `rate` for each completed year, at most 20 %. -/
def increase (rate : Nat) (o : Officer) : Nat := min (rate * o.completedYears) 2000

/-- Decree čl. 13 st. 4 (quoted above): 0,6 % for each completed year, at most 20 %.

Conditions: a police officer of the canton (the situation type; decree čl. 1). -/
def decree : Norm Officer (Qty .basisPoint) :=
  { source := { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw,
                act := "Uredba o plaćama, naknadama i platnoj listi policijskih službenika",
                gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 6/22, 16/23", article := "čl. 13 st. 4" }
    enacted := 20220716
    scope := fun _ => True
    deontic := exactly fun o => ⟨increase 60 o⟩ }

/-- ZPS čl. 98 st. 3 (quoted above): 0,5 % for each completed year, at most 20 %.

Conditions: a police officer of the canton (the situation type). -/
def law : Norm Officer (Qty .basisPoint) :=
  { source := { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
                act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde",
                gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21",
                article := "čl. 98 st. 3" }
    enacted := 20191113
    scope := fun _ => True
    deontic := exactly fun o => ⟨increase 50 o⟩ }

/-- An officer with exactly 10 completed years. -/
def witness : Officer := { completedYears := 10 }

/-- The two collide for every officer with 1 to 39 completed years. -/
theorem collide_of_years (o : Officer) (h₁ : 1 ≤ o.completedYears) (h₂ : o.completedYears ≤ 39) : Collide decree law o := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, clash_exactly (Qty.ne_of_val_ne ?_)⟩
  show min (60 * o.completedYears) 2000 ≠ min (50 * o.completedYears) 2000
  omega

theorem unsettled : ¬ Settled decree law ∧ ¬ Settled law decree :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- An officer with 10 completed years and only the basic salary: the decree orders an increase of 6 %, the law one of 5 %. One increase is paid.
The decree stands below the law and neither has a clause that gives way, so no reconciling rule decides. -/
theorem conflict : GenuineConflict decree law :=
  ⟨witness, collide_of_years witness (by decide) (by decide), unsettled⟩

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails law decree witness :=
  (superior_beats_posterior (a := law) (b := decree) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl trivial) (Norm.applies_of_no_exceptions rfl trivial)).2

/-- Control: from 40 completed years both increases are 20 %. -/
theorem no_collision_forty (o : Officer) (h : 40 ≤ o.completedYears) : ¬ Collide decree law o := by
  intro ⟨_, _, hc⟩
  refine hc ⟨2000⟩ ⟨?_, ?_⟩
  · show (⟨2000⟩ : Qty .basisPoint) = ⟨min (60 * o.completedYears) 2000⟩
    rw [Qty.ext_iff']; show 2000 = min (60 * o.completedYears) 2000; omega
  · show (⟨2000⟩ : Qty .basisPoint) = ⟨min (50 * o.completedYears) 2000⟩
    rw [Qty.ext_iff']; show 2000 = min (50 * o.completedYears) 2000; omega

/-- The reading not taken: the law's rate as a minimum. -/
def lawMinimum : Norm Officer (Qty .basisPoint) :=
  { law with deontic := atLeast fun o => ⟨increase 50 o⟩ }

/-- Control: against a minimum of 0,5 % the decree's 0,6 % never collides. -/
theorem compatible_if_minimum (o : Officer) : ¬ Collide decree lawMinimum o := by
  intro ⟨_, _, hc⟩
  refine hc ⟨increase 60 o⟩ ⟨rfl, ?_⟩
  show min (50 * o.completedYears) 2000 ≤ min (60 * o.completedYears) 2000
  omega

end BihLaw.Findings.Bih2419
