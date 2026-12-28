import BihLaw.Defects

/-!
# BIH-2509, cross-check (MH-2706): an amount set by a decision nobody may take

Written from the articles, before the first module was opened.

Zakon o materijalnoj podršci porodicama s djecom (52/22, 58/24):

* čl. 44 st. 1: 'Novčanom kaznom od 10.000,00 do 15.000,00 KM kaznit će se za prekršaj pravno lice ako za vrijeme "Dječje nedjelje" ne naplaćuje novčani iznos utvrđen
  odlukom Vlade Federacije u skladu s članom 33. ovoga zakona.' The conditions are joined: a legal person, that week (the first of October, čl. 32 st. 1), no
  charge, and an amount that is *set by a decision of the Government* and *in accordance with čl. 33*.
* čl. 33 st. 1: 'tokom cijelog mjeseca oktobra naplaćivat će se novčani iznosi u visini od' 1 % on tickets for transport, 1 % on postal items, 1 % on tickets for
  events, 1 % on recordings. No item is left open and no body is named. St. 2 lets a cantonal regulation settle the payment into the budget otherwise.
* The other acts the Law provides for here: the programmes of čl. 32 st. 3, the cantonal minister of finance on 'način naplate i evidentiranja' (čl. 34), the cantonal
  minister on the distribution (čl. 35 st. 2). None sets an amount, and the Government of the Federation is given nothing to decide in the whole Law.
* Zakon o prekršajima čl. 4: no one is punished for an act that no law or regulation based on law made a misdemeanour before. So the words cannot be read away
  against the person charged.

**Reading.** An amount is 'utvrđen odlukom' when the decision determines it. Where the Law has fixed the amount, a decision that repeats it determines nothing, and
one with another amount is not 'u skladu s članom 33.'. That a repeating decision sets nothing is an inference from the word 'utvrđen'; `live_if_repetition_counts`
shows what the other reading gives. No provision of the Law, and none found in the corpus, calls for such a decision.

The wording is older: čl. 99 of the Zakon o osnovama socijalne zaštite fined the same omission with a reference to its čl. 95.
-/

namespace BihLaw.Findings.Bih2509CrossCheck

/-- The four charges of čl. 33 st. 1. -/
inductive Item where
  | transportTicket | postalItem | eventTicket | recording
  deriving DecidableEq

/-- What sets, or is said to set, the amount not charged; rates in thousandths of the price. -/
inductive Act where
  /-- čl. 33 st. 1 itself -/
  | lawItself
  /-- a decision of the Government of the Federation with a rate -/
  | governmentDecision (rate : Nat)
  /-- acts of cantonal ministers (čl. 34, 35), programmes (čl. 32), cantonal regulations (čl. 33 st. 2) -/
  | otherAct

structure Case where
  legalPerson : Bool
  /-- In the first week of October. -/
  childrensWeek : Bool
  item : Item
  charged : Bool
  act : Act

/-- What čl. 33 fixes: the rate of an item, or `none` where it leaves the amount to be set. -/
abbrev Rates := Item → Option Nat

/-- Čl. 33 st. 1: '1% na …' in each of the items a to d. -/
def cl33 : Rates
  | .transportTicket => some 10
  | .postalItem => some 10
  | .eventTicket => some 10
  | .recording => some 10

/-- 'utvrđen odlukom': the decision determines the amount, which the Law has left to be set. -/
def SetByDecision (r : Rates) (i : Item) : Prop := r i = none

/-- 'u skladu s članom 33.': the decision has no other rate than one čl. 33 fixes. -/
def Accords (r : Rates) (i : Item) (rate : Nat) : Prop := ∀ k, r i = some k → rate = k

def source : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 52/22, 58/24", article := "čl. 44 st. 1" }

/-- Čl. 44 st. 1, for given rates of čl. 33. The conduct is the fine in KM. -/
def fine (r : Rates) : Norm Case Nat :=
  { source
    enacted := 20220709
    scope := fun s => s.legalPerson = true ∧ s.childrensWeek = true ∧ s.charged = false ∧
      ∃ rate, s.act = .governmentDecision rate ∧ SetByDecision r s.item ∧ Accords r s.item rate
    deontic := .duty fun _ n => 10000 ≤ n ∧ n ≤ 15000 }

/-- **BIH-2509.** Čl. 33 fixes every amount, so none is set by a decision of the Government. -/
theorem defect : DeadRule (fine cl33) := by
  intro s ⟨_, _, _, _, _, hset, _⟩
  cases h : s.item <;> simp [SetByDecision, cl33, h] at hset

/-- A decision with another rate would not be in accordance with čl. 33 in any case. -/
theorem other_rate_not_in_accordance (i : Item) (rate : Nat) (h : rate ≠ 10) : ¬ Accords cl33 i rate := by
  intro ha
  cases i <;> exact h (ha 10 rfl)

/-- Control: had čl. 33 left the amounts to the Government, the fine would apply. -/
theorem live_if_left_open : ¬ DeadRule (fine fun _ => none) :=
  not_deadRule_of_scope (s := ⟨true, true, .eventTicket, false, .governmentDecision 10⟩)
    ⟨rfl, rfl, rfl, 10, rfl, rfl, fun _ h => by cases h⟩

/-- Control: the fine repaired to name the amount of čl. 33 itself applies. -/
def repaired : Norm Case Nat :=
  { fine cl33 with
    scope := fun s => s.legalPerson = true ∧ s.childrensWeek = true ∧ s.charged = false ∧ s.act = .lawItself }

theorem repaired_live : ¬ DeadRule repaired :=
  not_deadRule_of_scope (s := ⟨true, true, .eventTicket, false, .lawItself⟩) ⟨rfl, rfl, rfl, rfl⟩

/-- Reading not taken: a decision of the Government that only repeats the 1 % of čl. 33 already 'sets' it. -/
theorem live_if_repetition_counts :
    ¬ DeadRule ({ fine cl33 with
      scope := fun s => s.legalPerson = true ∧ s.childrensWeek = true ∧ s.charged = false ∧
        ∃ rate, s.act = .governmentDecision rate ∧ Accords cl33 s.item rate } : Norm Case Nat) :=
  not_deadRule_of_scope (s := ⟨true, true, .eventTicket, false, .governmentDecision 10⟩)
    ⟨rfl, rfl, rfl, 10, rfl, fun _ h => by cases h; rfl⟩

end BihLaw.Findings.Bih2509CrossCheck
