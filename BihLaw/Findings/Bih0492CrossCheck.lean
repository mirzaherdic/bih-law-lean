import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0492, cross-check (MH-566)

Second formalization, written without reading `BihLaw.Findings.Bih0492` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-566 and the texts in
`corpus/rs/zakon-o-porezu-na-dohodak/` (60/15 with 5/16 and the nine amending laws applied by the project, edit
list `scripts/corpus/amendments/rs-zakon-o-porezu-na-dohodak.json`; not an official consolidation) and
`corpus/rs/pravilnik-o-postupku-nacinu-obracuna-i-ostvarivanja-prava-na-oslobadjanje-i-prava-na-odbitak-od-poreske-osnovice-poreza-na-dohodak/`
(68/18 with 6/20 and 17/22 applied by the project).

**The texts.**

* Zakon o porezu na dohodak čl. 8 st. 2: "Porez na dohodak ostvaren po osnovu radnog odnosa ne plaća se na: …
  11) troškove pripremanja toplog obroka u vlastitim restoranima kod poslodavca ili toplog obroka isporučenog
  poslodavcu od lica registrovanog za usluge keteringa, a najviše do 0,75% prosječne neto plate u Republici za
  prethodnu godinu prema posljednjem podatku Republičkog zavoda za statistiku, dnevno po zaposlenom,". 56/22 čl. 1
  replaced "najviše do 4,5 KM dnevno" by the share (edit list).
* čl. 11 st. 1 tač. 1: income from personal receipts covers "isplate bruto plate i druge bruto isplate zaposlenom,
  uključujući regres, topli obrok, …": the meal above the exempt amount is taxed. čl. 2 st. 4: "Poreska oslobađanja
  i olakšice mogu se uvoditi samo ovim zakonom." čl. 10 st. 12: the minister prescribes by a rulebook "postupak,
  način obračuna i ostvarivanja prava na … oslobađanje iz člana 8.".
* Правилник čl. 12: "Порез на доходак не плаћа се на исплате које имају карактер накнаде трошкова припремања
  топлог оброка у властитим ресторанима код послодавца или топлог оброка испорученог послодавцу од лица
  регистрованог за услуге кетеринга, а највише до 4,5 КМ дневно по запосленом." čl. 4 st. 2 tač. 11 says the same
  ("… а највише до 4,5 КМ дневно по запосленом"). Neither 6/20 nor 17/22 changed the amount, and no later amending
  rulebook is known (its `meta.json`).

**Reading.** Both texts fix how much of an employee's daily hot meal is taxed: the part above the exempt amount.
For the law the exempt amount is 0,75 % of the previous year's average net wage in the Republic (the latest figure
of the statistics institute), rounded down to the fening; for the Pravilnik 4,5 KM. The duty is the payer's
computation of the taxed part (`Conduct.taxed`). The meal's conditions (own restaurant of the employer, or a meal
delivered by a registered caterer; per employee and day) are the same words in both and are one field.

**The witness.** An employee in an employment relationship is given a hot meal worth 7 KM a day from the
employer's own restaurant, in a year whose previous-year average net wage is 1.000 KM (a value chosen for the
witness, not a statistic read: any average above 600 KM gives an exempt amount above 4,5 KM, `collide_of`). The
law exempts all 7 KM (its cap is 7,50 KM); the Pravilnik taxes 2,50 KM.
-/

namespace BihLaw.Findings.Bih0492CrossCheck

open BihLaw

/-- One employee's hot meal on one day. Amounts in fening. -/
structure Situation where
  /-- income from an employment relationship ("po osnovu radnog odnosa", "лична примања") -/
  employment : Bool
  /-- a hot meal prepared in the employer's own restaurant or delivered to the employer by a registered caterer -/
  qualifyingMeal : Bool
  /-- the meal's value for the employee and day -/
  mealValue : Nat
  /-- the previous year's average net wage in the Republic, latest figure of the statistics institute -/
  avgNetWagePrevYear : Nat

/-- The payer's computation: the part of the day's meal on which income tax is paid. -/
structure Conduct where
  taxed : Nat

def zpd (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o porezu na dohodak",
    gazette := "Službeni glasnik Republike Srpske 60/15, 5/16, 66/18, 105/19, 123/20, 49/21, 119/21, 56/22, 112/23, 110/24, 114/25",
    article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку, начину обрачуна и остваривања права на ослобађање и права на одбитак од пореске основице пореза на доходак",
    gazette := "Službeni glasnik Republike Srpske 68/18, 6/20, 17/22", article }

/-- The law's daily cap: 0,75 % of the average net wage, rounded down to the fening. -/
def lawCap (s : Situation) : Nat := s.avgNetWagePrevYear * 75 / 10000

/-- 4,5 KM in fening. -/
def bylawCap : Nat := 450

/-- Taxed is the meal less the exempt amount, the exempt amount being the meal up to `cap`. -/
def TaxedAbove (cap : Nat) (s : Situation) (c : Conduct) : Prop :=
  c.taxed + min s.mealValue cap = s.mealValue

def Base (s : Situation) : Prop := s.employment = true ∧ s.qualifyingMeal = true

/-- Zakon o porezu na dohodak čl. 8 st. 2 tač. 11 (as 56/22 worded it), read with čl. 11 st. 1 tač. 1: the meal is
exempt "najviše do 0,75% prosječne neto plate u Republici za prethodnu godinu …, dnevno po zaposlenom", the rest
is taxed. Conditions: income from employment; a qualifying meal. -/
def lawMeal : Duty Situation Conduct :=
  { source := zpd "čl. 8 st. 2 tač. 11"
    applies := Base
    compliant := fun s c => TaxedAbove (lawCap s) s c }

/-- Правилник čl. 12 (and čl. 4 st. 2 tač. 11 in the same words), read with the law's čl. 11 st. 1 tač. 1: the
meal is exempt "највише до 4,5 КМ дневно по запосленом", the rest is taxed. Same conditions. -/
def bylawMeal (article : String) : Duty Situation Conduct :=
  { source := pravilnik article
    applies := Base
    compliant := fun s c => TaxedAbove bylawCap s c }

def a : Norm Situation Conduct := lawMeal.toNorm
def b : Norm Situation Conduct := (bylawMeal "čl. 12").toNorm
def b4 : Norm Situation Conduct := (bylawMeal "čl. 4 st. 2 tač. 11").toNorm

/-- Any qualifying meal above 4,5 KM a day, in a year whose law cap is above 4,5 KM, collides. -/
theorem collide_of (s : Situation) (hb : Base s) (hm : bylawCap < s.mealValue) (hc : bylawCap < lawCap s)
    (art : String) : Collide a (bylawMeal art).toNorm s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hb, Norm.applies_of_no_exceptions rfl hb, ?_⟩
  intro c ⟨h1, h2⟩
  simp only [a, lawMeal, bylawMeal, Duty.toNorm, TaxedAbove] at h1 h2
  simp only [bylawCap] at hm hc h2
  have e1 : min s.mealValue 450 = 450 := Nat.min_eq_right (Nat.le_of_lt hm)
  rw [e1] at h2
  rcases Nat.le_total s.mealValue (lawCap s) with h | h
  · rw [Nat.min_eq_left h] at h1
    omega
  · rw [Nat.min_eq_right h] at h1
    omega

/-- An employee's 7 KM meal from the employer's restaurant; previous-year average net wage 1.000 KM (the law's cap
7,50 KM). -/
def witness : Situation :=
  { employment := true, qualifyingMeal := true, mealValue := 700, avgNetWagePrevYear := 100000 }

theorem rank_ne : a.source.rank ≠ b.source.rank := by decide

/-- The law exempts the whole meal, the Pravilnik taxes 2,50 KM of it; a law against its bylaw, neither yielding. -/
theorem conflict : GenuineConflict a b :=
  ⟨witness, collide_of witness ⟨rfl, rfl⟩ (by decide) (by decide) "čl. 12",
    unsettled_of_rank_ne rank_ne (fun h => h) (fun h => h)⟩

/-- The same for čl. 4 st. 2 tač. 11. -/
theorem conflict_4 : GenuineConflict a b4 :=
  ⟨witness, collide_of witness ⟨rfl, rfl⟩ (by decide) (by decide) "čl. 4 st. 2 tač. 11",
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Before 56/22 the law said "najviše do 4,5 KM dnevno": with that cap the two never collide. -/
theorem no_collision_old_cap (s : Situation) (art : String) :
    ¬ Collide { lawMeal.toNorm with deontic := .duty (TaxedAbove bylawCap) }
      (bylawMeal art).toNorm s := by
  intro ⟨_, _, h⟩
  exact h ⟨s.mealValue - min s.mealValue bylawCap⟩ ⟨by
    show s.mealValue - min s.mealValue bylawCap + min s.mealValue bylawCap = s.mealValue
    have := Nat.min_le_left s.mealValue bylawCap
    omega, by
    show s.mealValue - min s.mealValue bylawCap + min s.mealValue bylawCap = s.mealValue
    have := Nat.min_le_left s.mealValue bylawCap
    omega⟩

end BihLaw.Findings.Bih0492CrossCheck
