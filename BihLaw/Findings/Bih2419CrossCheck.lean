import BihLaw.Defeasible

/-!
# BIH-2419, cross-check (MH-2269): 0,6 % or 0,5 % for each completed year of service

Decree of Bosansko-podrinjski kanton Goražde on police pay, čl. 13 st. 4, against čl. 98 st. 3 of the canton's police
officials law. Both count 'svaku navršenu godinu radnog staža' and stop at 20 %. The law fixes the rate itself; its čl. 107
and 141 tač. f leave the Government coefficients, allowances and the pay slip, not this rate, and no clause lets a decree
give more.
Written from the claim and the corpus text, before the first module was opened.
-/

namespace BihLaw.Findings.Bih2419CrossCheck

open BihLaw

def decreeSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw
    act := "Uredba o plaćama, naknadama i platnoj listi policijskih službenika"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 6/22, 16/23"
    article }

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law
    act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21"
    article }

/-- One monthly salary of a police officer of the canton's Uprava policije. -/
structure Salary where
  /-- month of the salary, YYYYMM -/
  month : Nat
  /-- officer employed in the Uprava policije (decree čl. 1, law čl. 2 st. 1) -/
  officer : Bool
  /-- months of 'radni staž' -/
  serviceMonths : Nat
  /-- the award for exceptional results is paid this month: in the decree's sum (čl. 13 st. 1), not in the law's (čl. 98
  st. 2, čl. 100) -/
  award : Bool

/-- 'Navršene godine'. -/
def years (s : Salary) : Nat := s.serviceMonths / 12

/-- The increase of the salary, in tenths of a percent. -/
abbrev Increase := Nat

/-- Čl. 13 st. 4: 'Plaća policijskog službenika iz stava (1) ovog člana uvećava se za 0,6% za svaku navršenu godinu radnog
staža, s tim da ukupno povećanje ne može biti veće od 20%.' Applied from 1. 6. 2022 (čl. 32). -/
def decree : Norm Salary Increase :=
  { source := decreeSource "čl. 13 st. 4", enacted := 20220716
    scope := fun s => s.officer = true ∧ 202206 ≤ s.month
    deontic := .duty fun s c => c = min (6 * years s) 200 }

/-- Čl. 98 st. 3: 'Plaća policijskog službenika iz stava (2) ovog člana uvećava se za 0,5% za svaku navršenu godinu radnog
staža, s tim da ukupno povećanje ne može biti veće od 20%.' In force since 13. 11. 2019. -/
def law : Norm Salary Increase :=
  { source := lawSource "čl. 98 st. 3", enacted := 20191113
    scope := fun s => s.officer = true ∧ 201912 ≤ s.month
    deontic := .duty fun s c => c = min (5 * years s) 200 }

theorem unsettled : ¬ Settled decree law ∧ ¬ Settled law decree :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The cantonal law is the norm to apply (*lex superior*). -/
theorem law_prevails : PrevailsBy .superior law decree :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

/-- Every officer with one to 39 completed years. -/
theorem collide_of {s : Salary} (ho : s.officer = true) (hm : 202206 ≤ s.month) (h1 : 1 ≤ years s) (h2 : years s < 40) :
    Collide decree law s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨ho, hm⟩, Norm.applies_of_no_exceptions rfl ⟨ho, by omega⟩, ?_⟩
  intro (c : Nat) ⟨ha, hb⟩
  have ha : c = min (6 * years s) 200 := ha
  have hb : c = min (5 * years s) 200 := hb
  omega

/-- September 2026, ten completed years, no award that month, so both acts increase the same sum. -/
def witness : Salary := ⟨202609, true, 120, false⟩

/-- **Conflict.** After ten completed years the decree adds 6 %, the law 5 %, to the same salary. -/
theorem conflict : GenuineConflict decree law :=
  ⟨witness, collide_of rfl (by decide) (by decide) (by decide), unsettled⟩

/-- Control: from 40 years on both give 20 %. -/
theorem no_collision_at_cap {s : Salary} (h : 40 ≤ years s) : ¬ Collide decree law s := by
  intro hc
  refine hc.2.2 200 ⟨?_, ?_⟩
  · show 200 = min (6 * years s) 200
    omega
  · show 200 = min (5 * years s) 200
    omega

/-- Control: were the law's rate a minimum, the decree's would meet it. The law writes 'uvećava se za 0,5%', without
'najmanje', and puts a maximum beside it. -/
theorem no_collision_if_minimum (s : Salary) :
    ¬ Collide decree { law with deontic := .duty fun s c => min (5 * years s) 200 ≤ c } s := by
  intro hc
  refine hc.2.2 (min (6 * years s) 200) ⟨rfl, ?_⟩
  show min (5 * years s) 200 ≤ min (6 * years s) 200
  omega

end BihLaw.Findings.Bih2419CrossCheck
