import BihLaw.Defeasible

/-!
# BIH-3227, second formalization (MH-2405)

Written from the claim and the articles alone. Čl. 9 st. 1 tač. 3 of the law taxes services a taxpayer does for its own business when the VAT on
them would not be fully deductible, at any value; the rulebook applies it to construction work only above 10.000 KM.
-/

namespace BihLaw.Findings.Bih3227CrossCheck

/-- The VAT law, consolidated text of April 2025. -/
def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost"
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article := article }

/-- The rulebook the Upravni odbor UIO issued under čl. 70 of the law. -/
def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost"
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26"
    article := article }

/-- Work on immovable property in Bosnia and Herzegovina by a taxpayer or its employees. -/
structure Situation where
  /-- 'u svrhe njegovog poslovanja' -/
  forOwnBusiness : Bool
  /-- VAT on the same service from another taxpayer would be fully deductible. -/
  fullyDeductible : Bool
  /-- 'građevinski radovi i bilo koje vrste renoviranja ili adaptacije nepokretne imovine' -/
  constructionWork : Bool
  /-- Done by the taxpayer itself or its employees. -/
  byOwnStaff : Bool
  /-- On property the taxpayer owns or lets. -/
  ownOrLetProperty : Bool
  /-- The result is a thing the taxpayer built and puts to its own use: a supply of goods (čl. 6 st. 1 tač. 1), so no
  service (čl. 8 st. 1). -/
  builtGoods : Bool
  /-- The supplier is exempt under čl. 24 st. 1 tač. 2 (health) or 9 (culture) and works only for its own needs, without
  distorting competition. -/
  exemptOwnNeeds : Bool
  /-- KM, the works on this property in the calendar year. -/
  yearValue : Nat
  deriving Repr, DecidableEq

inductive Treatment where
  | taxed
  | untaxed
  deriving Repr, DecidableEq

/-- Čl. 9 st. 1 tač. 3: "Prometom usluga uz naknadu smatra se i: … pružanje usluga koje poreski obveznik vrši u svrhe njegovog
poslovanja, kada PDV na takvu uslugu, da je pruža drugi poreski obveznik, ne bi bilo moguće u potpunosti odbiti." No
threshold. Čl. 24 st. 1 tač. 10 exempts supplies by persons exempt under tač. 2 and 9 'isključivo za njihove vlastite
potrebe'. -/
def lawTaxes : Norm Situation Treatment :=
  { source := law "čl. 9 st. 1 tač. 3"
    scope := fun s => s.forOwnBusiness = true ∧ s.fullyDeductible = false
    exceptions :=
      [{ source := law "čl. 24 st. 1 tač. 10", holds := fun s => s.exemptOwnNeeds = true },
       { source := law "čl. 6 st. 1 tač. 1; čl. 8 st. 1", holds := fun s => s.builtGoods = true }]
    deontic := .duty fun _ c => c = .taxed }

/-- Rulebook čl. 19a: "Član 9. stav (1) tačka 3. Zakona primjenjuje se na građevinske radove i bilo koje vrste renoviranja ili
adaptacije nepokretne imovine čija vrijednost po nepokretnoj imovini prelazi 10.000 KM u jednoj kalendarskoj godini, a koje
sam porezni obveznik ili njegovi uposleni izvode na nepokretnoj imovini čiji je vlasnik porezni obveznik ili koju on
iznajmljuje." Read as setting the limit from which such works are taxed: works up to it are left untaxed. A sum with no
effect below it would say nothing, since the law already taxes the works above it. -/
def rulebookFrees : Norm Situation Treatment :=
  { source := rulebook "čl. 19a"
    scope := fun s => s.forOwnBusiness = true ∧ s.fullyDeductible = false ∧ s.constructionWork = true ∧
      s.byOwnStaff = true ∧ s.ownOrLetProperty = true ∧ s.yearValue ≤ 10000
    deontic := .permission fun _ c => c = .untaxed }

/-- An insurer that also has taxed supplies, so with partial deduction (čl. 25 st. 1 tač. 1, čl. 33), has its own staff
repaint the offices it owns; the year's works there are worth 5 000 KM. -/
def offices : Situation :=
  { forOwnBusiness := true, fullyDeductible := false, constructionWork := true, byOwnStaff := true, ownOrLetProperty := true
    builtGoods := false, exemptOwnNeeds := false, yearValue := 5000 }

/-- **BIH-3227.** The law taxes the repainting, the rulebook does not. The rulebook is narrower, but a bylaw is not a special
rule to its law. -/
theorem conflict : GenuineConflict rulebookFrees lawTaxes :=
  ⟨offices, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, by decide⟩,
      ⟨⟨rfl, rfl⟩, by simp [lawTaxes, offices]⟩, .untaxed, rfl, fun e => by cases e⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

theorem law_prevails : PrevailsBy .superior lawTaxes rulebookFrees :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

/-- Control: a health or cultural institution working for itself is exempt under the law too. -/
theorem no_collision_exempt (s : Situation) (h : s.exemptOwnNeeds = true) : ¬ Collide rulebookFrees lawTaxes s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- Control: above the limit nothing collides. -/
theorem no_collision_above (s : Situation) (h : 10000 < s.yearValue) : ¬ Collide rulebookFrees lawTaxes s :=
  fun hc => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h hc.1.1.2.2.2.2.2)

end BihLaw.Findings.Bih3227CrossCheck
