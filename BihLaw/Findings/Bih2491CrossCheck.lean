import BihLaw.Defeasible

/-!
# BIH-2491, cross-check (MH-2294)

Second formalization, made from the claim and the articles alone. Who may approve spending from the
current reserve ('tekuća rezerva') of the budget of Srednjobosanski kanton in 2026.
-/

namespace BihLaw.Findings.Bih2491CrossCheck

/-- Who approves. -/
inductive Approver where
  | government
  | premier
  | deputyPremier
  | financeMinister
  deriving DecidableEq

/-- A wish to spend from a budget's current reserve. Amounts in fening. -/
structure Spending where
  /-- the budget is that of Srednjobosanski kanton for 2026 -/
  cantonBudget2026 : Bool
  /-- a purpose the reserve serves: not planned, or planned too low because it could not be foreseen,
  or one the Government decides on (FBiH čl. 60 st. 1, SBK čl. 12 st. 1) -/
  reservePurpose : Bool
  /-- a loan: 'ne mogu se koristiti za pozajmljivanje' (FBiH čl. 60 st. 4) -/
  loan : Bool
  amount : Nat
  /-- the minister of finance is also a deputy of the prime minister -/
  ministerIsDeputy : Bool

def cantonLaw : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o izvršavanju Budžeta Srednjobosanskog kantona za 2026. godinu"
    gazette := "Službene novine Srednjobosanskog kantona 1/26, 2/26, 9/26"
    article := "čl. 13 st. 3" }

def budgetLaw : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o budžetima u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 102/13, 9/14 (ispravka), 13/14, 8/15, 91/15, 102/15, 104/16, 5/18, 11/19, 99/19, 25a/22, 7/25, 6/26"
    article := "čl. 61 st. 1, čl. 66" }

/-- SBK čl. 13 st. 3: 'Ministar finansija odobrava sredstva Tekuće rezerve Budžeta u iznosu do
150.950,00 KM.' For the purposes of čl. 12 st. 1. Čl. 57: where other laws on the manner of executing the
Budget are contrary to this one, 'primjenjuju se odredbe ovog Zakona'; the clause has no effect on a
norm of another legal order. -/
def ministerApproves : Norm Spending Approver :=
  { source := cantonLaw
    enacted := 20260730
    scope := fun s => s.cantonBudget2026 = true ∧ s.reservePurpose = true ∧ s.amount ≤ 15095000
    overrides := fun _ => True
    deontic := .permission fun _ who => who = .financeMinister }

/-- FBiH čl. 61 st. 1: 'Korištenje sredstava tekuće rezerve iz člana 60. ovog zakona odobrava do
određenih iznosa u skladu sa zakonom o izvršavanju budžeta Vlada na prijedlog Ministarstva finansija,
premijer i zamjenici premijera.' Čl. 66: 'Odredbe čl. od 46. do 65. ovog zakona shodno se primjenjuju kod
izvršavanja budžeta kantona'. Read as a closed list: the Ministry of Finance proposes, it does not
approve. A minister who is also a deputy of the prime minister is on the list. Čl. 105: 'U slučaju da su
odredbe drugih zakona i propisa u suprotnosti sa ovim zakonom, primjenjivat će se ovaj zakon.' -/
def closedList : Norm Spending Approver :=
  { source := budgetLaw
    enacted := 20140102
    scope := fun s => s.reservePurpose = true ∧ s.loan = false
    overrides := fun _ => True
    deontic := .duty fun s who => who = .government ∨ who = .premier ∨ who = .deputyPremier ∨
      (who = .financeMinister ∧ s.ministerIsDeputy = true) }

/-- October 2026: 40.000 KM for the repair of a road after a landslide no one could foresee. The
minister of finance of the canton holds no other office. -/
def witness : Spending :=
  { cantonBudget2026 := true, reservePurpose := true, loan := false, amount := 4000000
    ministerIsDeputy := false }

/-- The minister's approval is what the canton's law allows, for a purpose and an amount within its
limits; the same approval is not one of those the Federation's law names. -/
theorem conflict : GenuineConflict ministerApproves closedList := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨.financeMinister, rfl, ?_⟩⟩, ?_⟩
  · simp [witness]
  · exact unsettled_of_order_ne (by simp [ministerApproves, closedList, cantonLaw, budgetLaw]) id id

/-- Where the minister is a deputy of the prime minister too, nothing collides. -/
theorem none_if_deputy (s : Spending) (h : s.ministerIsDeputy = true) :
    ¬ GenuineConflictAt ministerApproves closedList s := by
  rintro ⟨⟨_, _, who, hw, hn⟩, _⟩
  exact hn (Or.inr (Or.inr (Or.inr ⟨hw, h⟩)))

/-! ## Controls: other readings -/

/-- 'Shodno' read so that, in a canton whose Government has a prime minister and ministers only
(Ustav Srednjobosanskog kantona čl. 49 st. 1), the minister of finance stands where the Federation's
law has the deputies, who are themselves ministers there (Ustav Federacije čl. IV.B.4). The same norm
results if 'u skladu sa zakonom o izvršavanju budžeta' left the persons, and not the amounts alone, to
the budget execution law. -/
def openList : Norm Spending Approver :=
  { closedList with
    deontic := .duty fun _ who => who = .government ∨ who = .premier ∨ who = .deputyPremier ∨
      who = .financeMinister }

/-- On either of these readings nothing collides. -/
theorem none_if_minister_fits : ¬ GenuineConflict ministerApproves openList := by
  rintro ⟨_, ⟨_, _, who, hw, hn⟩, _⟩
  exact hn (Or.inr (Or.inr (Or.inr hw)))

end BihLaw.Findings.Bih2491CrossCheck
