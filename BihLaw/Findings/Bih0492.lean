import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0492: tax-free hot meal: up to 0,75% of the previous year's average net wage a day (RS Zakon o porezu na dohodak čl. 8 st. 2 tač. 11, as 56/22 worded it) vs up to 4,5 KM a day (RS Pravilnik on exemptions and deductions čl. 4 st. 2 tač. 11 and čl. 12)

Zakon o porezu na dohodak (Republika Srpska; Službeni glasnik Republike Srpske 60/15, 5/16, 66/18, 105/19, 123/20,
49/21, 119/21, 56/22, 112/23, 110/24, 114/25; not an official consolidated text: 60/15 with its correction and the
amending laws applied in `corpus/`) and the RS Minister of Finance's Правилник о поступку, начину обрачуна и
остваривања права на ослобађање и права на одбитак од пореске основице пореза на доходак (Službeni glasnik Republike
Srpske 68/18, 6/20, 17/22; 68/18 with 6/20 and 17/22 applied in `corpus/`), adopted under čl. 10 of the law, in force
on 1 September 2018 (čl. 26). Formalized in MH-553.

Law čl. 8 st. 2 (st. 1 before 105/19 put a new st. 1 at the head of the article): 'Porez na dohodak ostvaren po osnovu
radnog odnosa ne plaća se na: … 11) troškove pripremanja toplog obroka u vlastitim restoranima kod poslodavca ili
toplog obroka isporučenog poslodavcu od lica registrovanog za usluge keteringa, a najviše do 0,75% prosječne neto plate
u Republici za prethodnu godinu prema posljednjem podatku Republičkog zavoda za statistiku, dnevno po zaposlenom,'.
56/22 (in force on the eighth day after its publication in 2022) replaced '4,5 KM' by the words from '0,75%' to
'statistiku,' (`meta.json` notes); 112/23, 110/24 and 114/25 did not change the point (114/25 added tač. 13 to the
list). čl. 11 st. 1 tač. 1: income from employment includes 'topli obrok'.
Rulebook čl. 4 st. 2: 'Порез на доходак од личних примања не плаћа се на: … 11) трошкове припремања топлог оброка у
властитим ресторанима код послодавца или топлог оброка испорученог послодавцу од лица регистрованог за услуге
кетеринга, а највише до 4,5 КМ дневно по запосленом,'; čl. 12 repeats the 4,5 KM. Neither 6/20 nor 17/22 changed
these points: 17/22 (February 2022) predates 56/22 and kept the figure the law then had. The Ministry's archived
folders hold no later amending rulebook; a later one cannot be excluded (`meta.json`).

Modelling choices.
* Situation: one working day of one employee given a hot meal by the employer in its own restaurant or delivered by a
  registered caterer (both provisions name the same two cases), the meal's value in fening, and the RS average net
  monthly wage for the previous year as last published by the Republički zavod za statistiku, in fening.
* Conduct: the part of the day's meal the payer treats as taxable personal income (law čl. 11), in fening. Each
  provision fixes it: the value above its tax-free maximum, nothing if the meal is within it. One payment, one taxable
  amount: `exactly`.
* The law's maximum is 0,75 % of the average net wage, rounded down to the fening (75 basis points; the rounding moves
  the cap by less than one fening and changes nothing below).
* The statistics institute's figure is not in `corpus/`. The witness takes 1.000,00 KM for it, as an illustration;
  `collide_of_cap_ne` proves the collision for **every** figure whose 0,75 % is not exactly 4,50 KM (any average net
  wage outside 600,00–601,33 KM): a meal worth the higher of the two maxima is then taxed differently by the two
  provisions. `no_collision_if_cap_eq` is the control: if 0,75 % of the figure were 4,50 KM the two would agree.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0492

open BihLaw BihLaw.Patterns

/-- One working day of one employee in Republika Srpska given a hot meal by the employer. -/
structure MealDay where
  /-- The receipt is income from employment ('po osnovu radnog odnosa'). -/
  employment : Bool
  /-- The meal is prepared in the employer's own restaurant or delivered to the employer by a registered caterer. -/
  ownRestaurantOrCatering : Bool
  /-- The value of the day's meal, in fening. -/
  mealValue : Nat
  /-- The RS average net monthly wage for the previous year, as last published by the Republički zavod za statistiku,
  in fening. -/
  avgNetWage : Nat
  deriving Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o porezu na dohodak",
    gazette := "Službeni glasnik Republike Srpske 60/15, 5/16, 66/18, 105/19, 123/20, 49/21, 119/21, 56/22, 112/23, 110/24, 114/25",
    article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку, начину обрачуна и остваривања права на ослобађање и права на одбитак од пореске основице пореза на доходак",
    gazette := "Službeni glasnik Republike Srpske 68/18, 6/20, 17/22", article }

/-- The law's daily maximum: 0,75 % of the average net wage, in fening, rounded down. -/
def lawCap (d : MealDay) : Nat := d.avgNetWage * 75 / 10000

/-- The rulebook's daily maximum: 4,50 KM. -/
def rulebookCap : Nat := 450

/-- Law čl. 8 st. 2 tač. 11: "Porez na dohodak ostvaren po osnovu radnog odnosa ne plaća se na: … troškove
pripremanja toplog obroka u vlastitim restoranima kod poslodavca ili toplog obroka isporučenog poslodavcu od lica
registrovanog za usluge keteringa, a najviše do 0,75% prosječne neto plate u Republici za prethodnu godinu prema
posljednjem podatku Republičkog zavoda za statistiku, dnevno po zaposlenom,"

Conditions encoded: employment income; a meal in the employer's own restaurant or from a registered caterer. Fixed: the
taxable part is the value above 0,75 % of the average net wage. -/
def lawExemption : Norm MealDay (Qty .fening) :=
  { source := lawSrc "čl. 8 st. 2 tač. 11"
    scope := fun d => d.employment = true ∧ d.ownRestaurantOrCatering = true
    deontic := exactly fun d => ⟨d.mealValue - lawCap d⟩ }

/-- Rulebook čl. 4 st. 2 tač. 11 (and čl. 12): "Порез на доходак од личних примања не плаћа се на: … трошкове
припремања топлог оброка у властитим ресторанима код послодавца или топлог оброка испорученог послодавцу од лица
регистрованог за услуге кетеринга, а највише до 4,5 КМ дневно по запосленом,"

Conditions encoded: employment income; a meal in the employer's own restaurant or from a registered caterer. Fixed: the
taxable part is the value above 4,50 KM. -/
def rulebookExemption : Norm MealDay (Qty .fening) :=
  { source := rulebookSrc "čl. 4 st. 2 tač. 11"
    scope := fun d => d.employment = true ∧ d.ownRestaurantOrCatering = true
    deontic := exactly fun d => ⟨d.mealValue - rulebookCap⟩ }

/-- Witness: a catered meal worth 6,00 KM, with an average net wage of 1.000,00 KM taken for illustration (the law's
maximum is then 7,50 KM). -/
def witness : MealDay :=
  { employment := true, ownRestaurantOrCatering := true, mealValue := 600, avgNetWage := 100000 }

theorem collide : Collide rulebookExemption lawExemption witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    clash_exactly (by decide)⟩

/-- The witness in words: in 2026 an RS employer has a registered caterer deliver a hot meal worth 6,00 KM a day to
each employee. Under the law the meal is within the tax-free maximum (0,75 % of the average net wage; at 1.000,00 KM a
month that is 7,50 KM), so the employer withholds no income tax on it; under the rulebook only 4,50 KM is tax-free and
the employer must treat 1,50 KM a day as taxable personal income and withhold tax on it. One payment, two taxable
amounts: no conduct of the payer honours both. The rulebook is a bylaw of the law and neither yields, so no reconciling
rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict rulebookExemption lawExemption :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- For **every** published average net wage whose 0,75 % (in fening) is not exactly 4,50 KM, a meal worth the higher
of the two maxima is taxed differently by the two provisions: the collision does not depend on the statistics
institute's figure, except in the window 600,00–601,33 KM. -/
theorem collide_of_cap_ne (d : MealDay) (he : d.employment = true) (ho : d.ownRestaurantOrCatering = true)
    (hcap : lawCap d ≠ rulebookCap) (hm : d.mealValue = max (lawCap d) rulebookCap) :
    Collide rulebookExemption lawExemption d :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨he, ho⟩,
    Norm.applies_of_no_exceptions rfl ⟨he, ho⟩,
    clash_exactly (fun h => by
      have h' : d.mealValue - rulebookCap = d.mealValue - lawCap d := congrArg Qty.val h
      rw [hm] at h'
      simp only [Nat.max_def] at h'
      split at h' <;> omega)⟩

/-- Control: if 0,75 % of the figure were exactly 4,50 KM, the two provisions would fix the same taxable part for every
meal. -/
theorem no_collision_if_cap_eq (d : MealDay) (h : lawCap d = rulebookCap) :
    ¬ Collide rulebookExemption lawExemption d := by
  intro ⟨_, _, hc⟩
  apply hc ⟨d.mealValue - rulebookCap⟩
  show _ = _ ∧ _ = _
  refine ⟨rfl, ?_⟩
  show (⟨d.mealValue - rulebookCap⟩ : Qty .fening) = ⟨d.mealValue - lawCap d⟩
  rw [h]

end BihLaw.Findings.Bih0492
