import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2582 (rejected): holiday allowance on a first employment: 1/6 of the yearly amount for each full month (regres decision čl. 2 st. 3) vs at most one pay base (pay law čl. 33 st. 1)

Formalized in MH-1904.

Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine (Službeni glasnik BiH 50/08 to 41/26; "PL"), čl. 33 st. 1: 'visina regresa može iznositi maksimalno do visine utvrđene osnovice za obračun
plaća u tekućoj fiskalnoj godini'; st. 2: the Council of Ministers sets the amount.

Odluka o načinu i postupku ostvarivanja prava na regres za godišnji odmor … (38/09, 70/09, 87/15):
* čl. 1: it regulates 'način i postupak ostvarivanja prava … na regres …, u skladu sa članom 33.' of the PL.
* čl. 2 st. 3: 'Zaposleni koji se prvi put zaposli ili koji ima prekid rada između dva radna odnosa duži od pet dana ima pravo na regres u iznosu od 1/6 regresa utvrđenog u skladu sa članom 33. stav (2) Zakona
  … i to za svaki navršeni puni mjesec tokom fiskalne godine.'

Zakon o radu u institucijama Bosne i Hercegovine čl. 26 st. 1: 'Zaposlenik koji se prvi put zaposli ili koji ima prekid rada između dva radna odnosa duži od pet dana, stiče pravo na godišnji odmor nakon šest
mjeseci neprekidnog rada.'

**Six sixths are the whole.** The decision gives a share of the yearly allowance. It takes the group word for word from čl. 26 st. 1 of the labour law, which gives the whole leave after six months, and the
denominator is those six months. So from the sixth month the whole allowance is due and no more, and nothing collides (`not_genuine`). No words of the decision say 'najviše': an inference. Read by the letter,
with a seventh and every later sixth on top, the two collide (`conflict_if_no_limit`), and a beginner would get up to twice what a colleague with the whole year gets (`double_if_no_limit`).
-/

namespace BihLaw.Findings.Bih2582

open BihLaw

/-- The year in which an employee of an institution of BiH is employed for the first time, or after a break of more than five days. Amounts in fening. -/
structure Year where
  /-- full months of work in the fiscal year up to the payment -/
  months : Nat
  /-- the pay base of the year -/
  base : Nat
  /-- the yearly holiday allowance the Council of Ministers has set -/
  yearly : Nat
  /-- PL čl. 33 st. 1, 2: it is set within the limit (2025 to 2027: equal to the base) -/
  within : yearly ≤ base

/-- Conduct: the allowance paid, in sixths of a fening, so that no rounding enters. -/
abbrev Sixths := Nat

/-- PL čl. 33 st. 1 (quoted above). -/
def law : Norm Year Sixths :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine",
                gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26",
                article := "čl. 33 st. 1" }
    enacted := 20080701
    scope := fun _ => True
    deontic := .duty fun y paid => paid ≤ 6 * y.base }

/-- Regres decision čl. 2 st. 3 (quoted above): one sixth for each full month, and the whole from the sixth month. -/
def decision : Norm Year Sixths :=
  { source := { jurisdiction := .state, rank := .bylaw,
                act := "Odluka o načinu i postupku ostvarivanja prava na regres za godišnji odmor u institucijama Bosne i Hercegovine",
                gazette := "Službeni glasnik BiH 38/09, 70/09, 87/15", article := "čl. 2 st. 3" }
    scope := fun y => 1 ≤ y.months
    deontic := .permission fun y paid => paid = min 6 y.months * y.yearly }

theorem no_collision (y : Year) : ¬ Collide decision law y := by
  intro ⟨_, _, paid, h, hn⟩
  apply hn
  show paid ≤ 6 * y.base
  have h' : paid = min 6 y.months * y.yearly := h
  rw [h']
  exact Nat.mul_le_mul (Nat.min_le_left _ _) y.within

/-- As a share of the yearly allowance, what the decision gives never passes the law's limit. -/
theorem not_genuine : ¬ GenuineConflict decision law :=
  fun ⟨y, h, _⟩ => no_collision y h

/-- From the sixth month the whole yearly allowance is due. -/
theorem whole_from_sixth_month (y : Year) (h : 6 ≤ y.months) : min 6 y.months * y.yearly = 6 * y.yearly := by
  rw [Nat.min_eq_left h]

/-! ## Control: the reading by the letter -/

/-- The reading not taken: a further sixth for every month after the sixth. -/
def decisionNoLimit : Norm Year Sixths :=
  { decision with deontic := .permission fun y paid => paid = y.months * y.yearly }

/-- First employment on 1 February 2026, ten full months by the end of November; base and yearly allowance 690,86 KM. -/
def witness : Year := { months := 10, base := 69086, yearly := 69086, within := Nat.le_refl _ }

/-- Ten sixths are 1.151,43 KM; the law stops at 690,86 KM. -/
theorem conflict_if_no_limit : GenuineConflict decisionNoLimit law :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (show 1 ≤ 10 by decide), Norm.applies_of_no_exceptions rfl trivial,
      10 * 69086, rfl, show ¬ 10 * 69086 ≤ 6 * 69086 by decide⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On that reading twelve full months give twice the yearly allowance. -/
theorem double_if_no_limit (yearly : Nat) : 12 * yearly = 2 * (6 * yearly) := by omega

end BihLaw.Findings.Bih2582
