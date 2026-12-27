import BihLaw.Defeasible

/-!
# BIH-3212, second formalization (MH-2405)

Written from the claim and the articles alone. Zakon o PDV čl. 5 st. 1 makes the private use of business goods a supply of goods, čl. 9
st. 1 tač. 1 makes it a supply of services; čl. 20 gives the two supplies different tax bases.
-/

namespace BihLaw.Findings.Bih3212CrossCheck

/-- The VAT law, consolidated text of April 2025. -/
def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost"
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article := article }

inductive Beneficiary where
  | taxpayer
  | employee
  | other
  deriving Repr, DecidableEq

/-- What the taxpayer does with the goods. -/
inductive Act where
  /-- Uses them, and keeps them ('koristi', 'upotreba'). -/
  | use
  /-- Disposes of them free of charge or for a reduced consideration ('raspolaže'). -/
  | dispose
  deriving Repr, DecidableEq

/-- Goods of a taxpayer in Bosnia and Herzegovina (čl. 1, 3, 12). Amounts are in KM without VAT. -/
structure Situation where
  /-- 'dobra koja čine dio njegove poslovne imovine' -/
  businessAsset : Bool
  /-- The use serves no business purpose. -/
  nonBusiness : Bool
  beneficiary : Beneficiary
  act : Act
  /-- VAT on the goods themselves is wholly or partly deductible. -/
  deductible : Bool
  /-- VAT on their component parts is wholly or partly deductible. -/
  deductibleParts : Bool
  /-- One of the gifts, samples or food donations of čl. 5 st. 2. -/
  excludedGift : Bool
  /-- 'nabavna cijena tih ili sličnih dobara u momentu prometa' -/
  purchasePrice : Nat
  /-- The market value of the goods. -/
  goodsMarket : Nat
  /-- The market value of the use made of them. -/
  useMarket : Nat
  /-- What the beneficiary pays. -/
  consideration : Nat
  deriving Repr, DecidableEq

inductive Supply where
  | goods
  | services
  deriving Repr, DecidableEq

/-- How the taxpayer accounts for the transaction. One transaction is one supply: čl. 8 st. 1 calls services what
'ne čini promet dobara'. -/
structure Treatment where
  supply : Supply
  base : Nat
  deriving Repr, DecidableEq

/-- Čl. 5 st. 1, first case: "Kada dobra koja čine dio njegove poslovne imovine poreski obveznik koristi u privatne svrhe
ili u privatne svrhe svojih zaposlenika, … te ako se PDV na dobra koja su u pitanju ili njihove sastavne dijelove može u
potpunosti ili djelimično odbiti, takva upotreba ili raspolaganje smatra se prometom dobara izvršenim uz naknadu." -/
def privateUse (s : Situation) : Prop :=
  s.businessAsset = true ∧ s.nonBusiness = true ∧ s.act = .use ∧
    (s.beneficiary = .taxpayer ∨ s.beneficiary = .employee) ∧ (s.deductible = true ∨ s.deductibleParts = true)

/-- Čl. 20 st. 6: "U slučaju prometa dobara iz čl. 5. i 6. ovog zakona, osnovicom se smatra nabavna cijena tih ili sličnih
dobara u momentu prometa, bez PDV-a." St. 8 names the market value of the goods where the consideration is lower or
absent; the norm accepts either base, so nothing rests on how st. 6 and st. 8 relate. -/
def goodsBase (s : Situation) (c : Treatment) : Prop :=
  c.supply = .goods ∧ (c.base = s.purchasePrice ∨ (s.consideration < s.goodsMarket ∧ c.base = s.goodsMarket))

/-- Čl. 5 st. 1 with čl. 20 st. 6; the exceptions of čl. 5 st. 2. -/
def asGoods : Norm Situation Treatment :=
  { source := law "čl. 5 st. 1; čl. 20 st. 6"
    scope := privateUse
    exceptions := [{ source := law "čl. 5 st. 2", holds := fun s => s.excludedGift = true }]
    deontic := .duty goodsBase }

/-- Čl. 9 st. 1 tač. 1: "Prometom usluga uz naknadu smatra se i: 1. upotreba dobara koja čine dio poslovne imovine, za
vanposlovnu upotrebu poreskog obveznika, zaposlenih ili drugih lica, kada je PDV na takva dobra moguće u potpunosti ili
djelimično odbiti". Čl. 20 st. 7: "Osnovica za promet usluga iz člana 9. ovog zakona je iznos naknade za izvršene usluge."
Again st. 8 (the market value of the service, where the consideration is lower) is accepted too. -/
def asServices : Norm Situation Treatment :=
  { source := law "čl. 9 st. 1 tač. 1; čl. 20 st. 7"
    scope := fun s => s.businessAsset = true ∧ s.nonBusiness = true ∧ s.act = .use ∧ s.deductible = true
    deontic := .duty fun s c =>
      c.supply = .services ∧ (c.base = s.consideration ∨ (s.consideration < s.useMarket ∧ c.base = s.useMarket)) }

/-- An employee uses a company car bought for 20 000 KM (input VAT deducted) on a private trip, free of charge; the car is
worth 22 000 KM, its hire for the trip 500 KM. -/
def car : Situation :=
  { businessAsset := true, nonBusiness := true, beneficiary := .employee, act := .use, deductible := true
    deductibleParts := true, excludedGift := false, purchasePrice := 20000, goodsMarket := 22000, useMarket := 500
    consideration := 0 }

/-- The same car lent to a person who is neither the owner nor an employee. -/
def carToOther : Situation := { car with beneficiary := .other }

/-- Goods bought without deductible VAT, with parts whose VAT was deducted. -/
def carPartsOnly : Situation := { car with deductible := false }

/-- **BIH-3212.** The private trip is a use of business goods for an employee's private purposes (čl. 5 st. 1) and a use of
business goods for the non-business use of an employee (čl. 9 st. 1 tač. 1). The conditions of the two cross: only čl. 9
reaches other persons, only čl. 5 reaches goods whose parts alone carried deductible VAT. So neither is the special rule. -/
theorem conflict : GenuineConflict asGoods asServices := by
  refine ⟨car, ⟨⟨⟨rfl, rfl, rfl, Or.inr rfl, Or.inl rfl⟩, by simp [asGoods, car]⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := carPartsOnly) ⟨rfl, rfl, rfl, Or.inr rfl, Or.inr rfl⟩
        (fun h => Bool.noConfusion h.2.2.2))
      (not_moreSpecific_of (t := carToOther) ⟨rfl, rfl, rfl, rfl⟩
        (fun h => h.2.2.2.1.elim (fun e => by cases e) (fun e => by cases e)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  intro c h
  have h1 : c.supply = .goods := h.1.1
  have h2 : c.supply = .services := h.2.1
  rw [h1] at h2
  cases h2

/-- The amounts differ too, whichever of st. 6, 7 and 8 of čl. 20 is taken: no base fits both rules. -/
theorem bases_differ (c d : Treatment) (h : goodsBase car c)
    (h' : d.base = car.consideration ∨ (car.consideration < car.useMarket ∧ d.base = car.useMarket)) :
    c.base ≠ d.base := by
  have a : c.base = 20000 ∨ c.base = 22000 := h.2.imp id And.right
  have b : d.base = 0 ∨ d.base = 500 := h'.imp id And.right
  omega

/-! ## Readings that would order the articles

None is written in the law, and each empties words one of the articles uses. -/

/-- Čl. 5 st. 1 taken as one rule for use and disposal, its last case ('koristi robu u svrhe koje nisu povezane s njegovim
poslovnim djelatnostima') read as any non-business use by anybody. -/
def asGoodsWhole : Norm Situation Treatment :=
  { asGoods with
    scope := fun s => s.businessAsset = true ∧ s.nonBusiness = true ∧ (s.deductible = true ∨ s.deductibleParts = true) }

/-- On that reading čl. 9 st. 1 tač. 1 is the special rule and čl. 5 is left with disposals. It takes from čl. 5 the case
its first words name ('koristi u privatne svrhe'), save for goods with deductible parts only. -/
theorem settled_if_whole : Settled asServices asGoodsWhole :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.1, Or.inl h.2.2.2⟩,
      ⟨carPartsOnly, ⟨rfl, rfl, Or.inr rfl⟩, fun h => Bool.noConfusion h.2.2.2⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 9 st. 1 tač. 1 for the taxpayer and the employees alone, its list of persons compared one by one with čl. 5. -/
def asServicesOwn : Norm Situation Treatment :=
  { asServices with scope := fun s => asServices.scope s ∧ (s.beneficiary = .taxpayer ∨ s.beneficiary = .employee) }

/-- Added after the comparison with the first module: so compared, and with the goods and their parts taken whole, čl. 9 is
strictly narrower than the case of private use in čl. 5 and prevails. The conditions cross only through the persons. -/
theorem settled_if_persons_one_by_one : Settled asServicesOwn asGoods :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1.1, h.1.2.1, h.1.2.2.1, h.2, Or.inl h.1.2.2.2⟩,
      ⟨carPartsOnly, ⟨rfl, rfl, rfl, Or.inr rfl, Or.inr rfl⟩, fun h => Bool.noConfusion h.1.2.2.2⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 9 read as subject to čl. 8 st. 1 ('a koji ne čini promet dobara iz čl. 4. - 7.'). -/
def asServicesResidual : Norm Situation Treatment :=
  { asServices with yields := fun src => src.article = "čl. 5 st. 1; čl. 20 st. 6" }

/-- On that reading čl. 5 prevails for every use by the taxpayer and the employees, the persons čl. 9 st. 1 tač. 1 names
first: any case of čl. 9 for them is a case of čl. 5. -/
theorem residual_empties_cl9 (s : Situation) (h : asServicesResidual.scope s) (hb : s.beneficiary ≠ .other) :
    asGoods.scope s := by
  refine ⟨h.1, h.2.1, h.2.2.1, ?_, Or.inl h.2.2.2⟩
  cases hs : s.beneficiary with
  | taxpayer => exact Or.inl rfl
  | employee => exact Or.inr rfl
  | other => exact absurd hs hb

/-- The two readings together point opposite ways, so taking both settles nothing. -/
theorem readings_cancel :
    ¬ Settled asServicesResidual asGoodsWhole ∧ ¬ Settled asGoodsWhole asServicesResidual :=
  ⟨fun h => h.2 .express (Or.inl rfl),
    fun h => h.2 .specialis ⟨rfl, rfl, fun _ h => ⟨h.1, h.2.1, Or.inl h.2.2.2⟩,
      ⟨carPartsOnly, ⟨rfl, rfl, Or.inr rfl⟩, fun h => Bool.noConfusion h.2.2.2⟩⟩⟩

/-- Control: goods given away for good are no case of čl. 9 st. 1 tač. 1. -/
theorem no_collision_on_disposal (s : Situation) (h : s.act = .dispose) : ¬ Collide asGoods asServices s := by
  intro hc
  have := hc.2.1.1.2.2.1
  rw [h] at this
  cases this

end BihLaw.Findings.Bih3212CrossCheck
