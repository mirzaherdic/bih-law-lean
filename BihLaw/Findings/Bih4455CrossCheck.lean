import BihLaw.Defeasible

/-!
# BIH-4455, cross-check (MH-3967)

Second formalization, written from the claim and the articles in `corpus/` only.

One family member of a civilian killed in the war draws the family disability allowance. The law of West Herzegovina Canton fixes it at 25 %
of the base its Government sets (čl. 142 st. 1 and 2, čl. 136 st. 2); the federal law at 43 % of the base of its čl. 16 (čl. 35 tač. a).

Readings taken. (1) The canton's allowance is the federal right of čl. 11 st. 1 tač. e, exercised 'po ovom zakonu' (čl. 11 st. 2), not a second
one; the other reading: `no_collision_if_two_rights`. (2) The federal figure is a floor, since cantons may widen the rights (čl. 4). (3) No
decision of the canton's Government on the base of čl. 136 was found in the corpus, so both bases are data of the situation; the two duties
collide whenever 25 % of the one is less than 43 % of the other.
-/

namespace BihLaw.Findings.Bih4455CrossCheck

/-- Who asks. An extramarital partner with a common child and a year of common household counts as `spouse` in both laws (canton čl. 131 st. 2,
federal čl. 33 tač. e); children born out of wedlock, adopted children and stepchildren as `child`. -/
inductive Relation where
  | parent
  | adopter
  | stepparent
  | spouse
  | child
  deriving DecidableEq

structure Situation where
  /-- The person was killed, died or went missing in the events of canton čl. 128 st. 1, federal čl. 10 st. 1 tač. a. -/
  lostInWarEvents : Bool
  /-- Federal čl. 31: a civilian at that moment. -/
  civilian : Bool
  relation : Relation
  age : Nat
  male : Bool
  incapableOfWork : Bool
  /-- The child's incapacity began in the time both laws require. -/
  incapacityInTime : Bool
  regularSchooling : Bool
  /-- Canton čl. 141 st. 2: five years of support; federal čl. 34 tač. g: three years of common household. -/
  supportedFiveYears : Bool
  householdThreeYears : Bool
  /-- A parent with the prior right (federal čl. 34 tač. g). -/
  parentEntitled : Bool
  /-- How many family members draw the allowance after this person. -/
  members : Nat
  /-- Canton čl. 142 st. 3: a child without both parents. -/
  orphan : Bool
  /-- Canton čl. 144, federal čl. 34 tač. k and l: halves where there are several persons lost, or an allowance of one's own. -/
  severalGrounds : Bool
  /-- Canton čl. 8 st. 1, federal čl. 6 st. 1: the same right under other rules. -/
  sameRightElsewhere : Bool
  /-- Canton čl. 133, 164, 165; federal čl. 13, 14. -/
  convictedOrDetained : Bool
  citizen : Bool
  residentInCanton : Bool
  /-- `YYYYMMDD`; the federal law is applied from 1. 1. 2024 (čl. 58). -/
  date : Nat
  /-- Monthly base of canton čl. 136 st. 2, in fening. -/
  cantonalBase : Nat
  /-- Monthly base of federal čl. 16, in fening. -/
  federalBase : Nat
  /-- Federal čl. 49 st. 2 and 3: the Government of the Federation has cut the payments by a coefficient. -/
  coefficient : Bool

def cantonLaw (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački"
    rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom"
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/01, 11/02, 4/04, 9/05, 21/12, 13/14, 14/16, 9/22, 22/22, 8/26"
    article := article }

def federalLaw (article : String) : Source :=
  { jurisdiction := .fbih
    rank := .law
    act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 60/23"
    article := article }

/-- Canton čl. 140 st. 1, 141 st. 1 and 2, for a member who is the only one: a widow of 55 or a widower of 65 incapable of work; a child to 15, in
regular schooling to 19, or incapable of work in time; a parent without more; an adopter or a stepparent after five years of support. -/
def cantonalMember (s : Situation) : Prop :=
  match s.relation with
  | .parent => True
  | .adopter | .stepparent => s.supportedFiveYears = true
  | .spouse => (if s.male then 65 else 55) ≤ s.age ∧ s.incapableOfWork = true
  | .child => s.age < 15 ∨ (s.regularSchooling = true ∧ s.age < 19) ∨ (s.incapableOfWork = true ∧ s.incapacityInTime = true)

/-- Federal čl. 34: a widow of 50, a widower of 60, or earlier if incapable of work (tač. a); a child to 15, in schooling to 26, or incapable of
work in time (tač. b); parents and adopters (tač. f); a stepparent after three years of common household, if no parent or adopter has the right
(tač. g). -/
def federalMember (s : Situation) : Prop :=
  match s.relation with
  | .parent | .adopter => True
  | .stepparent => s.householdThreeYears = true ∧ s.parentEntitled = false
  | .spouse => (if s.male then 60 else 50) ≤ s.age ∨ s.incapableOfWork = true
  | .child => s.age < 15 ∨ (s.regularSchooling = true ∧ s.age < 26) ∨ (s.incapableOfWork = true ∧ s.incapacityInTime = true)

/-- Čl. 142 st. 2: 'Obiteljska invalidnina za jednog člana obitelji iznosi 25% mjesečno od osnovice iz stavka 1. ovog članka' (st. 1: the base of
čl. 136). 'Iznosi' fixes the amount. With čl. 128 st. 3, 139 st. 1 (who has the right), 132 st. 1 (citizens residing in the canton) and the
member's own conditions. The child without both parents (st. 3), several members (st. 4) and the halves of čl. 144 have rules of their own. The
conduct is the monthly amount paid, in fening. -/
def quarter : Norm Situation Nat where
  source := cantonLaw "čl. 142 st. 1 i 2, čl. 136, 139, 140, 141"
  scope := fun s => s.lostInWarEvents = true ∧ cantonalMember s ∧ s.members = 1 ∧ s.severalGrounds = false ∧
    s.citizen = true ∧ s.residentInCanton = true
  exceptions :=
    [ ⟨cantonLaw "čl. 142 st. 3", fun s => s.orphan = true⟩,
      ⟨cantonLaw "čl. 8 st. 1", fun s => s.sameRightElsewhere = true⟩,
      ⟨cantonLaw "čl. 133, 164, 165", fun s => s.convictedOrDetained = true⟩ ]
  deontic := .duty fun s paid => 100 * paid = 25 * s.cantonalBase

/-- Čl. 35 tač. a: 'za jednog člana porodice u visini 43% od osnovice' of čl. 16, for the members of čl. 31, 33 and 34, citizens residing in
the Federation (čl. 12 st. 1), since 1. 1. 2024 (čl. 58). 'Prava iz stava (1) tačke a) do e) … ostvaruju se po ovom zakonu' (čl. 11 st. 2).
Read as a floor, because čl. 4 lets cantons widen the rights. -/
def fortyThree : Norm Situation Nat where
  source := federalLaw "čl. 35 tač. a, čl. 11 st. 2, čl. 16, 31, 33, 34"
  scope := fun s => s.lostInWarEvents = true ∧ s.civilian = true ∧ federalMember s ∧ s.members = 1 ∧ s.severalGrounds = false ∧
    s.citizen = true ∧ s.residentInCanton = true ∧ 20240101 ≤ s.date
  exceptions :=
    [ ⟨federalLaw "čl. 6 st. 1", fun s => s.sameRightElsewhere = true⟩,
      ⟨federalLaw "čl. 13, 14", fun s => s.convictedOrDetained = true⟩,
      ⟨federalLaw "čl. 49 st. 2 i 3", fun s => s.coefficient = true⟩ ]
  deontic := .duty fun s paid => 43 * s.federalBase ≤ 100 * paid

/-- June 2026: the mother, aged 78, of a civilian killed by a shell in 1993 lives in Široki Brijeg and alone draws the allowance. Both bases
stand at the same level (500 KM, for the sum only). -/
def witness : Situation where
  lostInWarEvents := true
  civilian := true
  relation := .parent
  age := 78
  male := false
  incapableOfWork := false
  incapacityInTime := false
  regularSchooling := false
  supportedFiveYears := false
  householdThreeYears := false
  parentEntitled := true
  members := 1
  orphan := false
  severalGrounds := false
  sameRightElsewhere := false
  convictedOrDetained := false
  citizen := true
  residentInCanton := true
  date := 20260615
  cantonalBase := 50000
  federalBase := 50000
  coefficient := false

/-- The amounts cannot agree while the canton's base is below 1,72 times the federal one. -/
theorem clash_of_bases (s : Situation) (h : 25 * s.cantonalBase < 43 * s.federalBase) :
    Deontic.Clash quarter.deontic fortyThree.deontic s := by
  intro paid ⟨h1, h2⟩
  simp only at h1 h2
  omega

/-- **The conflict.** The canton's law has the mother paid 125 KM a month, no more and no less; the federal law at least 215 KM. Two legal
orders, and neither article gives way by its words. -/
theorem conflict : GenuineConflict quarter fortyThree := by
  refine ⟨witness, ⟨⟨⟨rfl, trivial, rfl, rfl, rfl, rfl⟩, ?_⟩, ⟨⟨rfl, rfl, trivial, rfl, rfl, rfl, rfl, by decide⟩, ?_⟩,
    clash_of_bases witness (by decide)⟩, ?_⟩
  · simp [quarter, witness]
  · simp [fortyThree, witness]
  · exact unsettled_of_order_ne (by simp [quarter, fortyThree, cantonLaw, federalLaw]) (fun h => h) (fun h => h)

/-! ## Controls -/

/-- A base of the canton at 1,72 times the federal one or more removes the collision (where 25 % of it is a whole number of fening). -/
theorem no_clash_if_base_high (s : Situation) (h : 43 * s.federalBase ≤ 25 * s.cantonalBase) (hd : 4 ∣ s.cantonalBase) :
    ¬ Deontic.Clash quarter.deontic fortyThree.deontic s := by
  obtain ⟨k, hk⟩ := hd
  intro hc
  exact hc k ⟨by simp only; omega, by simp only; omega⟩

/-- A federal coefficient (čl. 49) takes the case out. -/
theorem no_collision_if_coefficient (s : Situation) (h : s.coefficient = true) : ¬ Collide quarter fortyThree s :=
  not_collide_of_defeated_right ⟨_, by simp [fortyThree]; exact Or.inr (Or.inr rfl), h⟩

/-- The reading not taken: two rights, each paid by its own law (first the canton's sum, second the federal one). -/
def quarterOwn : Norm Situation (Nat × Nat) :=
  { source := quarter.source, scope := quarter.scope, exceptions := quarter.exceptions
    deontic := .duty fun s c => 100 * c.1 = 25 * s.cantonalBase }

def fortyThreeOwn : Norm Situation (Nat × Nat) :=
  { source := fortyThree.source, scope := fortyThree.scope, exceptions := fortyThree.exceptions
    deontic := .duty fun s c => 43 * s.federalBase ≤ 100 * c.2 }

theorem no_collision_if_two_rights (s : Situation) (hd : 4 ∣ s.cantonalBase) : ¬ Collide quarterOwn fortyThreeOwn s := by
  obtain ⟨k, hk⟩ := hd
  intro hc
  exact hc.2.2 (k, 43 * s.federalBase) ⟨by simp only; omega, by simp only; omega⟩

end BihLaw.Findings.Bih4455CrossCheck
