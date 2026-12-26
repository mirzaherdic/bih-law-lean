import BihLaw.Findings.Bih2426

/-!
# BIH-2425: basic salary of a Posavski police officer: base times the coefficient of the Government's bylaw (law čl. 94 st. 1 tač. a) vs that coefficient plus 0,5 (KU čl. 31 st. 5)

Formalized in MH-1834. Acts, short names and the question 'decree or agreement': `BihLaw/Findings/Bih2426.lean`.

Law (17/25):
* čl. 94 st. 1 tač. a: 'temeljna plaća: određuje se tako što se osnovica za obračun plaće određena sukladno članku 93. stavak (1) ovog Zakona pomnoži sa
  koeficijentom čina iz članka 93. stavak (2) i (5) ovog Zakona'.
* čl. 93 st. 5: 'Koeficijente činova podzakonskim aktom utvrđuje Vlada.' St. 4: where base times coefficient is less than 70 % of the average salary in the
  Federation, 'policijskom službeniku će se isplatiti plaća u navedenom postotku'.

Decree čl. 3: 'II. platni razred | Glavni inspektor | 12,0'; the other ranks 5,5 to 15,0.

KU:
* čl. 31 st. 5: 'Do donošenja Zakona o plaćama policijskih službenika primjenjivat će se platni razredi i koeficijenti iz Uredbe, uvećani za 0,5 za svaki
  platni razred.' St. 1: the basic salary is coefficient times base; st. 3: the same floor of 70 %.
* čl. 31 st. 4: 'Zakonom o plaćama policijskih službenika Županije Posavske će se propisati koeficijent za plaće, osnovica za plaće i naknade plaća i
  naknade koje nemaju karakter plaće.'

Readings.
* **The clash is with the law itself.** Čl. 94 orders the multiplication by the coefficient of čl. 93 st. 5, the one the Government set by a bylaw. That is
  the decree's: KU sets none of its own, it takes 'koeficijenti iz Uredbe' and raises them. So the law's norm has rank `law`, and neither KU's clause (čl. 2)
  nor any date reaches it. If a raised coefficient in an agreement the Government signed counts as one the Government set 'podzakonskim aktom', the
  law's figure is KU's and nothing collides (`no_collision_if_agreement_is_bylaw`).
* **17/25 is not the 'Zakon o plaćama policijskih službenika'.** KU čl. 31 st. 4 says what that law will prescribe: the coefficient and the base. 17/25 leaves
  both to the Government (čl. 93 st. 1, 5), so čl. 31 st. 5 has not lapsed. If it had, KU would not govern (`no_collision_if_lapsed`).
* 'Uvećani za 0,5 za svaki platni razred' is 0,5 added in every grade. Any other positive increase collides too (`collide_any_increase`).

Modelling choices: coefficients in tenths, the base and the federal average in whole KM, the salary in fening. Situation: a police officer's month after
28. 12. 2025, within KU's 36 months.
-/

namespace BihLaw.Findings.Bih2425

open BihLaw BihLaw.Patterns
open BihLaw.Findings.Bih2426 (agreementNorm agreementAct)

/-- A police officer's basic salary for a month. -/
structure Salary where
  /-- 'osnovica za obračun plaće', in KM -/
  base : Nat
  /-- The rank's coefficient in decree čl. 3, in tenths. -/
  coefficient : Nat
  /-- The average net salary in the Federation, as last published, in KM. -/
  federalAverage : Nat
  /-- A law on the salaries of police officers with the content of KU čl. 31 st. 4 has been adopted. -/
  payLawAdopted : Bool
  deriving Repr

/-- Base times coefficient (in tenths), at least 70 % of the average; in fening. -/
def pay (s : Salary) (coefficient : Nat) : Qty .fening := ⟨max (10 * (s.base * coefficient)) (70 * s.federalAverage)⟩

/-- Law čl. 94 st. 1 tač. a with čl. 93 st. 4, 5 and decree čl. 3 (quoted above). Conditions: a police officer (the situation type). -/
def law : Norm Salary (Qty .fening) :=
  { source := { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o policijskim službenicima Županije Posavske",
                gazette := "Narodne novine Županije Posavske 17/25", article := "čl. 94 st. 1 tač. a" }
    enacted := 20251228
    scope := fun _ => True
    deontic := exactly fun s => pay s s.coefficient }

/-- KU čl. 31 st. 5 with st. 1 and 3 (quoted above). Conditions: a police officer, no pay law adopted yet. -/
def agreement : Norm Salary (Qty .fening) :=
  agreementNorm "čl. 31 st. 5" (fun s => s.payLawAdopted = false) (exactly fun s => pay s (s.coefficient + 5))

/-- A chief inspector (12,0), the base of 185 KM in force from 1. 1. 2026; an average of 1.600 KM (illustrative). -/
def witness : Salary := { base := 185, coefficient := 120, federalAverage := 1600, payLawAdopted := false }

/-- The two amounts of the witness: 2.220,00 KM and 2.312,50 KM. -/
theorem amounts : pay witness 120 = km 2220 ∧ pay witness 125 = km 2312 50 := by decide

theorem unsettled : ¬ Settled agreement law ∧ ¬ Settled law agreement :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law gives a chief inspector 185 × 12,0 = 2.220,00 KM, the agreement 185 × 12,5 = 2.312,50 KM. One basic salary is paid. The agreement stands
below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict agreement law :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, clash_exactly (by decide)⟩, unsettled⟩

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails law agreement witness :=
  (superior_beats_posterior (a := law) (b := agreement) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl trivial)
    (Norm.applies_of_no_exceptions rfl (show witness.payLawAdopted = false from rfl))).2

/-- Any positive increase collides, for every officer whose raised salary is above the floor of 70 %. -/
theorem collide_any_increase (s : Salary) (k : Nat) (hb : 0 < s.base) (hk : 0 < k) (hp : s.payLawAdopted = false)
    (hf : 70 * s.federalAverage < 10 * (s.base * (s.coefficient + k))) :
    Collide { agreement with deontic := exactly fun s => pay s (s.coefficient + k) } law s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hp, Norm.applies_of_no_exceptions rfl trivial, clash_exactly (Qty.ne_of_val_ne ?_)⟩
  show max (10 * (s.base * (s.coefficient + k))) (70 * s.federalAverage) ≠ max (10 * (s.base * s.coefficient)) (70 * s.federalAverage)
  have h₁ : 0 < s.base * k := Nat.mul_pos hb hk
  have h₂ : s.base * (s.coefficient + k) = s.base * s.coefficient + s.base * k := Nat.mul_add _ _ _
  omega

/-- Control: in the lowest ranks the floor can hide the difference. -/
theorem no_collision_at_floor (s : Salary) (h : 10 * (s.base * (s.coefficient + 5)) ≤ 70 * s.federalAverage) : ¬ Collide agreement law s := by
  intro ⟨_, _, hc⟩
  have h₂ : s.base * (s.coefficient + 5) = s.base * s.coefficient + s.base * 5 := Nat.mul_add _ _ _
  refine hc ⟨70 * s.federalAverage⟩ ⟨Qty.ext_iff'.2 ?_, Qty.ext_iff'.2 ?_⟩
  · show 70 * s.federalAverage = max (10 * (s.base * (s.coefficient + 5))) (70 * s.federalAverage); omega
  · show 70 * s.federalAverage = max (10 * (s.base * s.coefficient)) (70 * s.federalAverage); omega

/-- Control: once a pay law is adopted (or if 17/25 is read as that law) the clause of the agreement no longer governs. -/
theorem no_collision_if_lapsed (s : Salary) (h : s.payLawAdopted = true) : ¬ Collide agreement law s := by
  intro hc
  have : s.payLawAdopted = false := hc.1.1
  rw [h] at this
  cases this

/-- Control: the law read as taking the coefficient raised in the agreement, as one the Government set by signing it. -/
theorem no_collision_if_agreement_is_bylaw (s : Salary) :
    ¬ Collide agreement { law with deontic := exactly fun s => pay s (s.coefficient + 5) } s :=
  fun ⟨_, _, hc⟩ => hc (pay s (s.coefficient + 5)) ⟨rfl, rfl⟩

end BihLaw.Findings.Bih2425
