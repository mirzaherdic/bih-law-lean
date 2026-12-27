import BihLaw.Defeasible

/-!
# BIH-3832, blind cross-check (MH-2579)

Independent second formalization, from the claim and the corpus text only. A person has their domicile in Brčko District, stays there fewer
than 183 days in the year and is employed there. By čl. 2 tač. e they are a resident, by tač. f a non-resident; čl. 8 st. 1 deducts the personal
deduction from the base, st. 2 does not.
-/

namespace BihLaw.Findings.Bih3832CrossCheck

/-- Zakon o porezu na dohodak of Brčko District, at the article given. -/
def zpd (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Zakon o porezu na dohodak"
    gazette := "Službeni glasnik Brčko distrikta BiH 60/10, 14/17, 24/20, 21/22, 45/22, 5/25"
    article }

/-- One natural person in one tax period (čl. 9: the calendar year). Amounts in KM. -/
structure Situation where
  /-- domicile ('prebivalište') in the District -/
  domicile : Bool
  /-- days spent in the District in the period, with or without breaks -/
  days : Nat
  /-- čl. 2 tač. e 3: income from the District's budget for employment outside the District -/
  budgetIncomeOutside : Bool
  /-- čl. 3 st. 1 tač. e: domicile in an entity, employed by an employer seated in the District -/
  entityDomicileDistrictEmployer : Bool
  /-- čl. 3 st. 1 tač. b: self-employed through a permanent place of business in the District -/
  permanentPlace : Bool
  /-- čl. 3 st. 1 tač. c: employed in the District -/
  employedInDistrict : Bool
  /-- čl. 3 st. 1 tač. d: income in the District from property, rights, capital or another taxable activity -/
  otherDistrictIncome : Bool
  /-- čl. 4: a person not subject to the tax (diplomats, consular staff, employees of the Office of the High Representative) -/
  exempt : Bool
  /-- čl. 37 st. 6: a treaty against double taxation provides otherwise -/
  treaty : Bool
  revenue : Nat
  carriedLoss : Nat
  costs : Nat
  /-- čl. 25 -/
  personalDeduction : Nat

/-- The tax base applied, in KM. -/
structure Conduct where
  base : Nat

/-- Čl. 2 tač. e, with the exception of čl. 3 st. 1 tač. e that adds persons. The three items are alternatives: item 3 asks for domicile again and
for work outside the District, which would be senseless beside items 1 and 2 as joint conditions (see `no_collision_if_joint`). -/
def Resident (s : Situation) : Prop :=
  s.domicile = true ∨ 183 ≤ s.days ∨ (s.domicile = true ∧ s.budgetIncomeOutside = true) ∨ s.entityDomicileDistrictEmployer = true

/-- Čl. 2 tač. f: 'je fizičko lice koje na području Distrikta boravi manje od 183 dana'. No word on domicile. -/
def NonResident (s : Situation) : Prop := s.days < 183

/-- Čl. 3 st. 1 tač. b, c, d. -/
def DistrictIncome (s : Situation) : Prop :=
  s.permanentPlace = true ∨ s.employedInDistrict = true ∨ s.otherDistrictIncome = true

/-- Čl. 3 st. 1 tač. a: a resident is taxed on income from inside and outside the District. -/
def outOfTax : List (Exception Situation) :=
  [ { source := zpd "čl. 4", holds := fun s => s.exempt = true }
  , { source := zpd "čl. 37 st. 6", holds := fun s => s.treaty = true } ]

/-- Čl. 8 st. 1: the resident's base is taxable income less carried loss, necessary costs 'i lični odbitak'. -/
def residentBase : Norm Situation Conduct where
  source := zpd "čl. 8 st. 1, čl. 2 tač. e, čl. 3 st. 1 tač. a"
  scope s := Resident s ∧ 0 < s.revenue
  exceptions := outOfTax
  deontic := .duty fun s c => c.base = s.revenue - (s.carriedLoss + s.costs + s.personalDeduction)

/-- Čl. 3 st. 1 tač. e: 'iznimno, rezidentom Distrikta smatra se i …'. Whom it deems a resident is no non-resident. Added after the comparison with
the first module, which has it. -/
def deemedResident : Exception Situation :=
  { source := zpd "čl. 3 st. 1 tač. e", holds := fun s => s.entityDomicileDistrictEmployer = true }

/-- Čl. 8 st. 2: the base of a non-resident of čl. 3 st. 1 tač. b, c, d is taxable income less carried loss and necessary costs. -/
def nonResidentBase : Norm Situation Conduct where
  source := zpd "čl. 8 st. 2, čl. 2 tač. f, čl. 3 st. 1 tač. b, c, d"
  scope s := NonResident s ∧ DistrictIncome s ∧ 0 < s.revenue
  exceptions := deemedResident :: outOfTax
  deontic := .duty fun s c => c.base = s.revenue - (s.carriedLoss + s.costs)

/-- Domicile in Brčko, employed there, 150 days spent there in the year (they live with a partner across the line); 30,000 KM of gross pay,
9,300 KM of contributions, the basic deduction of 14,400 KM (čl. 25 st. 1). -/
def witness : Situation :=
  { domicile := true, days := 150, budgetIncomeOutside := false, entityDomicileDistrictEmployer := false, permanentPlace := false
    employedInDistrict := true, otherDistrictIncome := false, exempt := false, treaty := false
    revenue := 30000, carriedLoss := 0, costs := 9300, personalDeduction := 14400 }

theorem unsettled : ¬ Settled residentBase nonResidentBase ∧ ¬ Settled nonResidentBase residentBase :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with days := 300 }) (by simp [residentBase, Resident, witness])
      (by simp [nonResidentBase, NonResident, witness]))
    (not_moreSpecific_of (t := { witness with domicile := false })
      (by simp [nonResidentBase, NonResident, DistrictIncome, witness]) (by simp [residentBase, Resident, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Whenever something is left before the personal deduction and there is one, the two bases differ. -/
theorem clash (s : Situation) (hr : s.carriedLoss + s.costs < s.revenue) (hd : 0 < s.personalDeduction) :
    Deontic.Clash residentBase.deontic nonResidentBase.deontic s := by
  intro c ⟨h1, h2⟩
  simp only [] at h1 h2
  omega

/-- The witness is a resident by domicile and a non-resident by days. The base must be 6,300 KM and 20,700 KM. -/
theorem conflict : GenuineConflict residentBase nonResidentBase := by
  refine ⟨witness, ⟨⟨by simp [residentBase, Resident, witness], ?_⟩,
    ⟨by simp [nonResidentBase, NonResident, DistrictIncome, witness], ?_⟩, clash witness (by decide) (by decide)⟩, unsettled⟩
  · simp [residentBase, outOfTax, witness]
  · simp [nonResidentBase, deemedResident, outOfTax, witness]

/-- A non-resident only where the person is not a resident. Čl. 9 st. 2 tač. a ('rezident … postane nerezident ili obrnuto') treats the two as exclusive, but
čl. 2 tač. f does not say so. -/
def nonResidentExclusive : Norm Situation Conduct :=
  { nonResidentBase with scope := fun s => nonResidentBase.scope s ∧ ¬ Resident s }

/-- Control: read so, nobody falls under both paragraphs. -/
theorem no_collision_if_exclusive (s : Situation) : ¬ Collide residentBase nonResidentExclusive s :=
  fun h => h.2.1.1.2 h.1.1.1

/-- The items of čl. 2 tač. e as joint conditions. -/
def residentJoint : Norm Situation Conduct :=
  { residentBase with scope := fun s => (s.domicile = true ∧ 183 ≤ s.days ∧ s.budgetIncomeOutside = true) ∧ 0 < s.revenue }

/-- Control: read so, nobody falls under both paragraphs either. -/
theorem no_collision_if_joint (s : Situation) : ¬ Collide residentJoint nonResidentBase s := by
  intro h
  have h1 : 183 ≤ s.days := h.1.1.1.2.1
  have h2 : s.days < 183 := h.2.1.1.1
  omega

end BihLaw.Findings.Bih3832CrossCheck
