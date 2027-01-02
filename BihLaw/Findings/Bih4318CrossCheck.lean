import BihLaw.Defeasible

/-!
# BIH-4318, cross-check (MH-3952)

Second formalization, written without reading `BihLaw.Findings.Bih4318` or the finding's explanation (`docs/method/cross-check.md`).
Written from the claim, `corpus/canton-posavski/zakon-o-zastiti-obitelji-s-djecom/` and
`corpus/fbih/zakon-o-materijalnoj-podrsci-porodicama-s-djecom/`.

* Canton čl. 36 tač. e: "Pravo na porodiljnu naknadu nezaposlenoj majci prestaje: … e) smještajem djeteta u udomiteljsku obitelj ili ustanovu
  socijalne skrbi." No word on who pays.
* Federation čl. 21 tač. e: "… prestaje: … e) smještajem djeteta u hraniteljsku porodicu ili ustanovu socijalne zaštite, ukoliko se troškovi
  smještaja djelimično ili u potpunosti obezbjeđuju iz budžetskih sredstava". Čl. 20 st. 4: the benefit "traje dok postoje uslovi za ostvarivanje
  prava, a najduže 12 mjeseci od dana rođenja djeteta".
* A placement at no cost to a budget exists: the canton's Zakon o socijalnoj zaštiti čl. 64 st. 3 and the federal Zakon o hraniteljstvu čl. 35
  st. 1 have the parent, a relative or whoever took it over pay; the budget pays only where a decision says so (čl. 35 st. 2).
* One benefit, not two: both are for the unemployed mother, 55% of the lowest wage, 12 months, with the same grounds of ending in the same
  order; the federal law has the cantons' budgets pay its benefit (čl. 29 st. 2) and orders the cantons to align their laws with it (čl. 45).
  An inference; `no_collision_if_two_benefits` is the other reading (an additional right, čl. 10 st. 3).
* Neither text gives way to the other. Dates and speciality play no part between two legal orders.
* Conduct: whether the benefit is paid for a month after the one of the placement (for that month itself both laws pay: canton čl. 35 st. 4,
  Federation čl. 20 st. 5).
-/

namespace BihLaw.Findings.Bih4318CrossCheck

open BihLaw

/-- A mother and her newborn, in a month after the child left the household or not. -/
structure Mother where
  /-- citizen of BiH (canton čl. 32 st. 1 a; Federation čl. 9 st. 1) -/
  citizen : Bool
  /-- years of unbroken residence in the canton, which lies in the Federation (canton čl. 32 st. 1 b: two; Federation čl. 9 st. 1: residence) -/
  residenceYears : Nat
  /-- in employment (canton čl. 32, 33, 36 a; Federation čl. 17, 18, 21 a, f) -/
  employed : Bool
  /-- registered with the employment service, in regular schooling, or not on the tax administration's list of the employed (čl. 33; čl. 18) -/
  registered : Bool
  /-- age of the child in months -/
  childMonths : Nat
  childDied : Bool
  askedToStop : Bool
  lostParentalCare : Bool
  /-- the child is placed in a foster family or a social care home -/
  placed : Bool
  /-- a public budget bears the cost of the placement, in whole or in part -/
  budgetPays : Bool
  /-- the benefit was granted before 23. 7. 2026 and goes on under the old decision (canton čl. 48) -/
  oldDecision : Bool

def cantonLaw : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zaštiti obitelji s djecom",
    gazette := "Narodne novine Županije Posavske 9/26", article := "čl. 36 tač. e" }

def federalLaw : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 52/22, 58/24", article := "čl. 21 tač. e" }

/-- The mother met the cantonal conditions of the benefit (čl. 32 st. 1, 33, 35 st. 1). -/
def Mother.cantonBenefit (m : Mother) : Prop :=
  m.citizen = true ∧ 2 ≤ m.residenceYears ∧ m.employed = false ∧ m.registered = true ∧ m.childMonths < 12 ∧ m.oldDecision = false

/-- čl. 36 tač. e: the placement ends the benefit. -/
def ends : Norm Mother Bool :=
  { source := cantonLaw,
    scope := fun m => m.cantonBenefit ∧ m.placed = true,
    deontic := .duty fun _ paid => paid = false }

/-- čl. 9, 17, 18, 20 st. 4 and 21: the benefit lasts while its conditions hold, at most 12 months, and none of the grounds a) to f) is there. -/
def lasts : Norm Mother Bool :=
  { source := federalLaw,
    scope := fun m => m.citizen = true ∧ 0 < m.residenceYears ∧ m.registered = true ∧ m.childMonths < 12 ∧
      m.employed = false ∧ m.childDied = false ∧ m.askedToStop = false ∧ m.lostParentalCare = false ∧
      ¬ (m.placed = true ∧ m.budgetPays = true),
    deontic := .permission fun _ paid => paid = true }

/-- An unemployed mother, five years in the canton; the child of six months is in a home that the grandparents pay for. -/
def witness : Mother :=
  { citizen := true, residenceYears := 5, employed := false, registered := true, childMonths := 6, childDied := false,
    askedToStop := false, lostParentalCare := false, placed := true, budgetPays := false, oldDecision := false }

theorem collide : Collide ends lasts witness :=
  ⟨Norm.applies_of_no_exceptions rfl (by simp [ends, Mother.cantonBenefit, witness]),
    Norm.applies_of_no_exceptions rfl (by simp [lasts, witness]),
    true, rfl, (by decide : ¬ (true = false))⟩

/-- The child is placed and no budget pays. Cantonal law ends the benefit; under federal law none of the grounds for ending it is there and the
mother keeps it. Two legal orders, and neither text gives way: the conflict is genuine. -/
theorem conflict : GenuineConflict ends lasts :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- Where a budget bears any part of the cost both laws end the benefit. -/
theorem no_collision_if_budget_pays (m : Mother) (h : m.budgetPays = true) : ¬ Collide ends lasts m :=
  fun hc => hc.2.1.1.2.2.2.2.2.2.2.2 ⟨hc.1.1.2, h⟩

/-- The other reading: the canton's benefit is a further right beside the federal one. Conduct: (cantonal paid, federal paid). -/
theorem no_collision_if_two_benefits (m : Mother) :
    ¬ Collide
      ({ source := cantonLaw, scope := ends.scope, deontic := .duty fun _ c => c.1 = false } : Norm Mother (Bool × Bool))
      { source := federalLaw, scope := lasts.scope, deontic := .duty fun _ c => c.2 = true } m :=
  fun hc => hc.2.2 (false, true) ⟨rfl, rfl⟩

end BihLaw.Findings.Bih4318CrossCheck
