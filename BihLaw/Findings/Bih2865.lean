import BihLaw.Defeasible

/-!
# BIH-2865 (rejected): costs of preventive vaccination and tests: the keeper's share (FBiH Zakon o veterinarstvu čl. 120, čl. 12 st. 3) gives way to financing from the budget, which is what the state law wants (čl. 45, 48, 49 st. 3)

Decided in MH-2016 from Službene novine Federacije BiH 46/00 and Službeni glasnik BiH 34/02.

Why the finding fails.
* **The FBiH share is a rest.** Čl. 12 st. 3: the keeper shares the costs 'ukoliko se ti troškovi ne podmiruju iz budžeta Federacije, kantona ili iz drugih izvora'. Čl. 120: 'osim ako je naredbom iz člana 12. stav 2. ovog
  zakona drugačije određeno'; by čl. 12 st. 2 that yearly act sets 'način finansiranja propisanih mjera'.
* **The state law wants the budget to pay.** Čl. 49 st. 3 takes the costs of čl. 45 out of what the keeper pays, and čl. 48 ('Finansiranje minimalnog obima …') says 'Finansiranje zadataka osigurava se iz budžetskih
  sredstava'.
* So an authority that finances the work from the budget and says so in the yearly act keeps both laws in every case (`budget_keeps_all`), and nothing collides (`not_genuine`, `not_genuine_remainder`). Where it does not, it
  breaks the state law; the FBiH law did not make it do so.

These are inferences from the two provisos, with the act under čl. 12 st. 2 read as part of the authorities' conduct. Controls: with the financing taken as given and čl. 49 st. 3 as a ban on charging, the two collide
(`conflict_if_financing_given`); if čl. 49 st. 3 only says what is not owed under the state law, nothing collides even then (`no_collision_if_only_not_owed`). The bracket at the end of čl. 49 st. 3, never closed, and
whether čl. 45 tač. 1 covers the vaccination or only its monitoring, do not matter to the result: either would only narrow the state rule.
-/

namespace BihLaw.Findings.Bih2865

open BihLaw

/-- A preventive vaccination or a diagnostic test of an animal. -/
structure Work where
  /-- Prescribed by the federal minister for the year (FBiH čl. 12 st. 1). -/
  prescribed : Bool
  /-- Among the works of state čl. 45 (tač. 1: 'dijagnostička terenska i laboratorijska … ispitivanja'). -/
  minimalScope : Bool
  /-- Its cost, in fening. -/
  cost : Nat
  /-- Only for the control: the act under čl. 12 st. 2 provides otherwise than čl. 120. -/
  orderedOtherwise : Bool
  deriving Repr

/-- How the authorities have the work paid. -/
structure Financing where
  /-- The act under čl. 12 st. 2 puts the cost on the budget. -/
  orderPutsOnBudget : Bool
  fromBudget : Nat
  fromKeeper : Nat
  deriving Repr

def fbihLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o veterinarstvu"
    gazette := "Službene novine Federacije BiH 46/00", article }

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o veterinarstvu u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 34/02", article }

/-- FBiH čl. 120: 'Držalac životinja učestvuje u podmirenju troškova preventivnih cijepljenja, dijagnostičkih i drugih ispitivanja, … osim ako je naredbom iz člana 12. stav 2. ovog zakona drugačije određeno.' -/
def keeperShares : Norm Work Financing :=
  { source := fbihLaw "čl. 120 st. 1"
    enacted := 20001110
    scope := fun w => w.prescribed = true ∧ 0 < w.cost
    deontic := .duty fun _ f => f.orderPutsOnBudget = true ∨ 0 < f.fromKeeper }

/-- FBiH čl. 12 st. 3: 'Držalac životinje učestvuje u podmirivanju troškova preventivnih cijepljenja i dijagnostičkih pretraživanja, … ukoliko se ti troškovi ne podmiruju iz budžeta Federacije, kantona ili iz
drugih izvora.' -/
def keeperPaysRest : Norm Work Financing :=
  { source := fbihLaw "čl. 12 st. 3"
    enacted := 20001110
    scope := fun w => w.prescribed = true ∧ 0 < w.cost
    deontic := .duty fun w f => f.fromBudget < w.cost → 0 < f.fromKeeper }

/-- State čl. 49 st. 3: the keeper pays 'troškove svih drugih radova za izvođenje mjera, koje su mu naložene, osim troškova iz čl. 45. i 46.'; čl. 48 st. 1: 'Finansiranje zadataka osigurava se iz budžetskih sredstava'.
Read as strongly as the words allow: the whole cost from the budget, nothing from the keeper. -/
def budgetPays : Norm Work Financing :=
  { source := stateLaw "čl. 49 st. 3, čl. 45 st. 1 tač. 1, čl. 48 st. 1"
    enacted := 20021130
    scope := fun w => w.minimalScope = true
    deontic := .duty fun w f => f.fromBudget = w.cost ∧ f.fromKeeper = 0 }

/-- The cost put on the budget by the yearly act and paid from it. -/
def allFromBudget (w : Work) : Financing := { orderPutsOnBudget := true, fromBudget := w.cost, fromKeeper := 0 }

/-- It keeps all three provisions, for every work. -/
theorem budget_keeps_all (w : Work) :
    ((allFromBudget w).orderPutsOnBudget = true ∨ 0 < (allFromBudget w).fromKeeper) ∧
      ((allFromBudget w).fromBudget < w.cost → 0 < (allFromBudget w).fromKeeper) ∧
      ((allFromBudget w).fromBudget = w.cost ∧ (allFromBudget w).fromKeeper = 0) :=
  ⟨Or.inl rfl, fun h => absurd h (Nat.lt_irrefl _), rfl, rfl⟩

theorem not_genuine : ¬ GenuineConflict keeperShares budgetPays :=
  fun ⟨w, h, _⟩ => h.2.2 (allFromBudget w) ⟨(budget_keeps_all w).1, (budget_keeps_all w).2.2⟩

theorem not_genuine_remainder : ¬ GenuineConflict keeperPaysRest budgetPays :=
  fun ⟨w, h, _⟩ => h.2.2 (allFromBudget w) (budget_keeps_all w).2

/-! ## Controls: the financing taken as given -/

/-- Čl. 120 with the act under čl. 12 st. 2 as a fact of the situation. -/
def keeperSharesGiven : Norm Work Nat :=
  { source := fbihLaw "čl. 120 st. 1"
    enacted := 20001110
    scope := fun w => w.prescribed = true ∧ 0 < w.cost
    exceptions := [{ source := fbihLaw "čl. 12 st. 2", holds := fun w => w.orderedOtherwise = true }]
    deontic := .duty fun _ paid => 0 < paid }

/-- State čl. 49 st. 3 as a ban on charging the keeper. -/
def noCharge : Norm Work Nat :=
  { source := stateLaw "čl. 49 st. 3"
    enacted := 20021130
    scope := fun w => w.minimalScope = true
    deontic := .duty fun _ paid => paid = 0 }

/-- The reading not taken: a test for which the minister's act says nothing of the budget. -/
theorem conflict_if_financing_given : GenuineConflict keeperSharesGiven noCharge := by
  refine ⟨{ prescribed := true, minimalScope := true, cost := 1000, orderedOtherwise := false },
    ⟨⟨⟨rfl, by decide⟩, fun e he hs => ?_⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  · cases List.mem_singleton.mp he
    exact Bool.noConfusion hs
  · intro c ⟨(h₁ : 0 < c), (h₂ : c = 0)⟩
    omega

/-- If čl. 49 st. 3 only leaves these costs out of the duty it lays down, it bans nothing. -/
theorem no_collision_if_only_not_owed (w : Work) :
    ¬ Collide keeperSharesGiven { noCharge with deontic := .duty fun _ _ => True } w :=
  fun h => h.2.2 1 ⟨Nat.one_pos, trivial⟩

end BihLaw.Findings.Bih2865
