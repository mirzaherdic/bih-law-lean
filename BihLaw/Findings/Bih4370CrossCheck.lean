import BihLaw.Defeasible

/-!
# BIH-4370, cross-check (MH-3963)

A second formalization, written from the claim and the articles alone.

The cantonal law pays for the care of another person only who needs it to go to work and back. The federal law gives the
right to people over 65 who need it for the basic needs of life, and leaves 'uvjeti i postupak' to the canton.
-/

namespace BihLaw.Findings.Bih4370CrossCheck

open BihLaw

def sbkAct : String := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom"
def sbkGazette : String :=
  "Službene novine Srednjobosanskog kantona 10/05 (prečišćeni tekst), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26"
def fbihAct : String :=
  "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom"
def fbihGazette : String :=
  "Službene novine Federacije BiH 36/99, 54/04, 39/06, 14/09, 45/16, 40/18, 16/23"

def sbk (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := sbkAct, gazette := sbkGazette, article }
def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := fbihAct, gazette := fbihGazette, article }

structure Case where
  /-- FBiH čl. 7 st. 4: who is no citizen of BiH has no right. -/
  citizenOfBiH : Bool
  /-- FBiH čl. 7 st. 1, SBK čl. 8: a final conviction for an offence against the constitutional order, humanity or
  international law. -/
  convicted : Bool
  /-- FBiH čl. 7 st. 2: 'isto pravo koristi ili može koristiti prema drugim propisima'. -/
  sameRightElsewhere : Bool
  /-- FBiH čl. 22 st. 2, SBK čl. 165: residence in a municipality of the canton. -/
  residesInCanton : Bool
  /-- FBiH čl. 26 st. 1: 'lica iznad 65 godina života'. -/
  age : Nat
  /-- FBiH čl. 26 st. 1: 'stara i nemoćna lica'. -/
  oldAndInfirm : Bool
  /-- FBiH čl. 26 st. 1: care strictly needed, 'zbog trajnih promjena u zdravstvenom stanju', 'za zadovoljavanje njihovih
  osnovnih životnih potreba'. -/
  careForBasicNeeds : Bool
  /-- SBK čl. 34 st. 1, second condition: constant help strictly needed 'za odlazak na posao i povratak s posla'. -/
  helpForWayToWork : Bool
  /-- SBK čl. 34 st. 1, first condition: placed in an institution. -/
  inInstitution : Bool
  /-- SBK čl. 34 st. 1, fourth condition: has the right to home care. -/
  homeCare : Bool
  /-- SBK čl. 34 st. 1, fifth condition: percent of invalidity found by the commission, with the need for care. -/
  invalidity : Nat
  commissionFoundNeed : Bool
  /-- Monthly income per family member and the applicant's own, and the canton's average net pay of the year before, in
  fening. -/
  incomePerMember : Nat
  ownIncome : Nat
  averageNetPay : Nat
  deriving Repr, DecidableEq

inductive Outcome where
  | receives
  | doesNotReceive
  deriving Repr, DecidableEq

/-- The conditions of SBK čl. 34 st. 1 apart from the second: no institution, no home care, at least 70% invalidity with the
need found, income per member up to 15% (17% at 100% invalidity) and own income up to 35% (38%) of the average net pay, and no
such right under other rules. -/
def OrdinaryCantonalConditions (s : Case) : Prop :=
  s.inInstitution = false ∧ s.homeCare = false ∧ 70 ≤ s.invalidity ∧ s.commissionFoundNeed = true ∧
  s.incomePerMember * 100 ≤ (if s.invalidity = 100 then 17 else 15) * s.averageNetPay ∧
  s.ownIncome * 100 ≤ (if s.invalidity = 100 then 38 else 35) * s.averageNetPay ∧
  s.sameRightElsewhere = false

/-- FBiH čl. 26 st. 1: 'Novčanu naknadu za pomoć i njegu od drugog lica mogu ostvariti lica iznad 65 godina života, ako su
stara i nemoćna lica kojima je zbog trajnih promjena u zdravstvenom stanju prijeko potrebna pomoć i njega od drugog lica za
zadovoljavanje njihovih osnovnih životnih potreba.' With čl. 7.

St. 3: 'Uvjeti i postupak u vezi sa ostvarivanjem prava iz stava 1. ovog člana uređuju se propisom kantona.' The canton's
ordinary conditions are therefore granted to it and stand in the scope. Left open is only whether it may also put another need
in the place of the one st. 1 names; here it may not. -/
def careForTheOld : Norm Case Outcome :=
  { source := fbih "čl. 26 st. 1, 3"
    scope := fun s =>
      s.citizenOfBiH = true ∧ s.convicted = false ∧ s.sameRightElsewhere = false ∧ s.residesInCanton = true ∧
      65 < s.age ∧ s.oldAndInfirm = true ∧ s.careForBasicNeeds = true ∧ OrdinaryCantonalConditions s
    deontic := .permission fun _ c => c = .receives }

/-- SBK čl. 34 st. 1: 'Novčanu naknadu za njegu i pomoć drugog lica može ostvariti lice pod sljedećim uvjetima: … – ako mu je
za odlazak na posao i povratak s posla prijeko potrebna stalna pomoć drugog lica …'. All the conditions are needed together,
and the article has no other for who does not work. -/
def wayToWork : Norm Case Outcome :=
  { source := sbk "čl. 34 st. 1"
    scope := fun s => s.residesInCanton = true
    deontic := .duty fun s c => c = .receives → s.helpForWayToWork = true ∧ OrdinaryCantonalConditions s }

/-- A pensioner of 78 with 80% invalidity; average net pay 1.300 KM, pension 190 KM. -/
def pensioner : Case :=
  { citizenOfBiH := true, convicted := false, sameRightElsewhere := false, residesInCanton := true, age := 78,
    oldAndInfirm := true, careForBasicNeeds := true, helpForWayToWork := false, inInstitution := false, homeCare := false,
    invalidity := 80, commissionFoundNeed := true, incomePerMember := 19000, ownIncome := 19000, averageNetPay := 130000 }

/-- The witness: a retired man of 78 in Travnik, living alone on a small income, cannot eat, wash or dress without help. He
meets federal čl. 26 st. 1 and every other condition of the canton, but he goes to no work, so the canton can never pay. -/
theorem conflict : GenuineConflict careForTheOld wayToWork := by
  refine ⟨pensioner, ⟨?_, ?_, .receives, rfl, ?_⟩,
    unsettled_of_order_ne (by simp [careForTheOld, wayToWork, sbk, fbih]) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [careForTheOld, OrdinaryCantonalConditions, pensioner])
  · exact Norm.applies_of_no_exceptions rfl (by simp [wayToWork, pensioner])
  · intro h
    have := (h rfl).1
    simp [pensioner] at this

/-- The collision is exactly the condition on the way to work: whoever meets it meets no collision. -/
theorem no_collision_for_who_goes_to_work (s : Case) (h : s.helpForWayToWork = true) :
    ¬ Collide careForTheOld wayToWork s := by
  rintro ⟨hf, _, c, _, hn⟩
  exact hn fun _ => ⟨h, hf.1.2.2.2.2.2.2.2⟩

/-- Control, the reading not taken: if st. 3 let the canton lay down any condition, this one too, the federal norm would give
way and the pair would be settled. The words 'uvjeti … uređuju se propisom kantona' carry no limit in themselves. -/
theorem settled_if_canton_sets_every_condition :
    Settled wayToWork { careForTheOld with yields := fun src => src.act = sbkAct } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by simp [SameOrder, wayToWork, careForTheOld, sbk, fbih])
  | posterior => exact absurd hp.1 (by simp [SameOrder, wayToWork, careForTheOld, sbk, fbih])
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (by simp [SameOrder, wayToWork, careForTheOld, sbk, fbih])
    · exact absurd h (by simp [careForTheOld, fbih])
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih4370CrossCheck
