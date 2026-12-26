import BihLaw.Defeasible

/-!
# BIH-2048, cross-check (MH-1815)

Seniority increase of the salary of a police officer of Županija Posavska: 0,5 % for each *started* year of *insurance
service*, 12 months of police work counting as 16, against the federal 0,5 % for each *full* year of *service at work*.

Written from the claim and the corpus only, before the first module was opened.
-/

namespace BihLaw.Findings.Bih2048CrossCheck

/-- One monthly salary of one police officer. Times are in months, amounts in fening. -/
structure Case where
  /-- Officer of the Uprava policije of the Ministry of Interior of Županija Posavska, with police powers (čl. 2 st. 1, 2). -/
  posavskiOfficer : Bool
  /-- Police officer in some cantonal ministry of interior (federal law čl. 31 st. 1). -/
  cantonalMinistryOfficer : Bool
  /-- Months effectively spent on police duties, full time. -/
  policeMonths : Nat
  /-- Months of other employment, insured and counted once. -/
  otherWorkMonths : Nat
  /-- Months insured without work (pension law čl. 24, 28). -/
  insuredWithoutWork : Nat
  /-- The added contribution for the increased duration was paid (pension law čl. 30 st. 1). -/
  addedContributionPaid : Bool
  /-- Base times rank coefficient. -/
  basic : Nat
  /-- Supplement and compensations of the month, outside the basic salary (federal čl. 7 st. 2; canton čl. 95, 96). -/
  supplements : Nat

/-- Police law čl. 111: 'Policijskim službenicima svakih efektivno provedenih 12 mjeseci na poslovima i zadacima računa se
kao 16 mjeseci staža osiguranja sa uvećanim trajanjem.' Each whole 12 months count as 16, a remainder once; without the
added contribution (pension law čl. 30 st. 1) the time counts once. -/
def countedPoliceMonths (s : Case) : Nat :=
  if s.addedContributionPaid then s.policeMonths / 12 * 16 + s.policeMonths % 12 else s.policeMonths

/-- `Staž osiguranja`, of effective and of increased duration (pension law čl. 23). -/
def insuranceMonths (s : Case) : Nat :=
  countedPoliceMonths s + s.otherWorkMonths + s.insuredWithoutWork

/-- `Radni staž`: time at work, each month once (the federal pay law keeps it apart from 'penzijski staž', čl. 18). -/
def workMonths (s : Case) : Nat := s.policeMonths + s.otherWorkMonths

/-- Years begun: a year counts from its first month. -/
def startedYears (months : Nat) : Nat := (months + 11) / 12

/-- The rate in tenths of a percent: 0,5 % a year, at most 20 %. -/
def rate (years : Nat) : Nat := min (5 * years) 200

/-- Čl. 94 st. 1 tač. b: 'staž osiguranja: temeljna plaća se uvećava za 0,5% za svaku započetu godinu staža osiguranja
policijskog službenika, s tim da ukupno uvećanje ne može biti veće od 20%.' Conditions: an officer of the canton's Uprava
policije. The conduct is the amount of the increase, in thousandths of a fening. In force from 28. 12. 2025 (čl. 140). -/
def cantonal : Norm Case Nat :=
  { source :=
      { jurisdiction := .canton "Posavski"
        rank := .law
        act := "Zakon o policijskim službenicima Županije Posavske"
        gazette := "Narodne novine Županije Posavske 17/25"
        article := "čl. 94 st. 1 tač. b, čl. 111" }
    enacted := 20251228
    scope := fun s => s.posavskiOfficer = true
    deontic := .duty fun s c => c = rate (startedYears (insuranceMonths s)) * s.basic }

/-- FBiH pay law čl. 31 st. 1: the pay of police officers 'u kantonalnim ministarstvima unutrašnjih poslova' is set 'kantonalnim
propisom koji će … biti usklađen sa … čl. 6., 7. i 9. ovog zakona', with čl. 7 st. 3: 'Plaća iz stava 2. ovog člana se povećava
za 0,5 % za svaku punu godinu radnog staža, s tim da ukupno povećanje ne može biti veće od 20 %.' The salary of st. 2 is the
basic salary with the supplement and the compensations. In force from 30. 7. 2010 (čl. 41). -/
def federal : Norm Case Nat :=
  { source :=
      { jurisdiction := .fbih
        rank := .law
        act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine"
        gazette := "Službene novine Federacije BiH 45/10"
        article := "čl. 31 st. 1, čl. 7 st. 3" }
    enacted := 20100730
    scope := fun s => s.cantonalMinistryOfficer = true
    deontic := .duty fun s c => c = rate (workMonths s / 12) * (s.basic + s.supplements) }

/-- Three years and one month of police work, basic salary 1.500 KM, no supplement in the month. -/
def witness : Case :=
  { posavskiOfficer := true, cantonalMinistryOfficer := true, policeMonths := 37, otherWorkMonths := 0,
    insuredWithoutWork := 0, addedContributionPaid := true, basic := 150000, supplements := 0 }

theorem unsettled : ¬ Settled cantonal federal ∧ ¬ Settled federal cantonal :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- **The conflict.** An officer of the Posavski police with 37 months of effective police work has 49 months of insurance
service, the fifth year begun: the canton gives 2,5 % of the basic salary, 37,50 KM. The federal rule gives three full
years, 1,5 %, 22,50 KM. There is no supplement in the month, so the base is the same under both laws. -/
theorem conflict : GenuineConflict cantonal federal := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ?_⟩, unsettled⟩
  intro c ⟨h₁, h₂⟩
  have h : (25 * 150000 : Nat) = 15 * 150000 := h₁.symm.trans h₂
  exact absurd h (by decide)

/-- The started year alone: were `radni staž` counted with the increased duration too, the same officer would have four full
years against five begun. The conflict does not rest on the reading of `radni staž`. -/
theorem differ_if_service_increased :
    rate (startedYears (insuranceMonths witness)) * witness.basic ≠
      rate (insuranceMonths witness / 12) * (witness.basic + witness.supplements) := by decide

/-- The increased duration alone: with exactly 36 months the four years are full, and still not three. -/
theorem differ_without_started_year :
    rate (startedYears (insuranceMonths { witness with policeMonths := 36 })) ≠
      rate (workMonths { witness with policeMonths := 36 } / 12) := by decide

/-- With the 30 % supplement of čl. 95 st. 3 the amounts differ as well: 37,50 KM against 29,25 KM. -/
theorem differ_with_supplement :
    rate (startedYears (insuranceMonths { witness with supplements := 45000 })) * 150000 ≠
      rate (workMonths { witness with supplements := 45000 } / 12) * (150000 + 45000) := by decide

end BihLaw.Findings.Bih2048CrossCheck
