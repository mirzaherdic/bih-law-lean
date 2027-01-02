import BihLaw.Defeasible

/-!
# BIH-4460, cross-check (MH-3967)

Second formalization, written from the claim and the articles in `corpus/` only.

A civilian victim of war dies with a monthly benefit due and not paid. Canton čl. 162: it is paid to the family members who lived with the
beneficiary in a common household until the death. Federal čl. 15 st. 2: it is part of the estate and is paid as the probate decision says.
Both laws say that the right itself is not inherited (canton čl. 8 st. 2, federal čl. 15 st. 1); this is about the sums already due.
-/

namespace BihLaw.Findings.Bih4460CrossCheck

/-- Two survivors are enough: one who lived with the beneficiary and one who did not. -/
inductive Person where
  | widow
  | son
  deriving DecidableEq

structure Situation where
  /-- The beneficiary of a money benefit of a civilian victim of war, resident in the canton, has died. -/
  beneficiaryDied : Bool
  residentInCanton : Bool
  citizen : Bool
  /-- The sum due before the death and not paid, in fening. -/
  arrears : Nat
  familyMember : Person → Bool
  /-- Canton čl. 162, čl. 5 st. 3: lived with the beneficiary in a common household until the death. -/
  commonHousehold : Person → Bool
  /-- There is a final probate decision, and what it gives each person of the arrears. -/
  probateDecided : Bool
  awarded : Person → Nat
  /-- `YYYYMMDD`; the federal law is applied from 1. 1. 2024 (čl. 58). -/
  date : Nat

/-- What each person is paid, in fening. -/
abbrev Payment := Person → Nat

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

/-- Čl. 162: 'Dospjeli a neisplaćeni iznosi novčanih primanja utvrđenih na osnovu ovog Zakona isplaćuju se članovima obitelji koji su s korisnikom do
dana njegove smrti živjeli u zajedničkom kućanstvu.' It applies where there is such a member. All of the arrears goes to them and nothing to
anyone else; how they share it the article does not say. -/
def toHousehold : Norm Situation Payment where
  source := cantonLaw "čl. 162"
  scope := fun s => s.beneficiaryDied = true ∧ s.residentInCanton = true ∧ s.citizen = true ∧ 0 < s.arrears ∧
    ∃ p, s.familyMember p = true ∧ s.commonHousehold p = true
  deontic := .duty fun s pay => pay .widow + pay .son = s.arrears ∧
    ∀ p, 0 < pay p → s.familyMember p = true ∧ s.commonHousehold p = true

/-- Čl. 15 st. 2: 'Dospjeli, a neisplaćeni iznosi novčanih primanja utvrđenih na osnovu ovog zakona za civilne žrtve rata, čine dio ostavinske mase i
isplaćuju se u skladu sa odlukom koja je donesena u ostavinskom postupku.' Applied from 1. 1. 2024. -/
def asProbateSays : Norm Situation Payment where
  source := federalLaw "čl. 15 st. 2"
  scope := fun s => s.beneficiaryDied = true ∧ s.residentInCanton = true ∧ s.citizen = true ∧ 0 < s.arrears ∧
    s.probateDecided = true ∧ 20240101 ≤ s.date
  deontic := .duty fun s pay => ∀ p, pay p = s.awarded p

/-- In 2026 a civilian victim of war in Posušje dies with 600 KM due. The widow lived with the deceased, the son has his own household in Mostar. The
probate decision gives each half: a spouse and a child inherit in equal parts (FBiH Zakon o nasljeđivanju čl. 10 st. 1 and 2). -/
def witness : Situation where
  beneficiaryDied := true
  residentInCanton := true
  citizen := true
  arrears := 60000
  familyMember := fun _ => true
  commonHousehold := fun p => p = .widow
  probateDecided := true
  awarded := fun _ => 30000
  date := 20261015

/-- Whenever the decision gives a part to someone outside the household, no payment keeps both. -/
theorem clash_of_outsider (s : Situation) (p : Person) (ha : 0 < s.awarded p) (hh : s.commonHousehold p = false) :
    Deontic.Clash toHousehold.deontic asProbateSays.deontic s := by
  intro pay ⟨⟨_, h1⟩, h2⟩
  have h := (h1 p (by rw [h2 p]; exact ha)).2
  exact absurd (h.symm.trans hh) (by decide)

/-- **The conflict.** The canton's law has the 600 KM paid to the widow alone; the federal law 300 KM to her and 300 KM to the son. Two legal
orders, and neither article gives way by its words. -/
theorem conflict : GenuineConflict toHousehold asProbateSays := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide, .widow, rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide, rfl, by decide⟩,
    clash_of_outsider witness .son (by decide) (by decide)⟩, ?_⟩
  exact unsettled_of_order_ne (by simp [toHousehold, asProbateSays, cantonLaw, federalLaw]) (fun h => h) (fun h => h)

/-! ## Controls -/

/-- Nothing collides where the probate decision gives all of it to family members of the household. -/
theorem no_clash_if_decision_agrees (s : Situation) (hsum : s.awarded .widow + s.awarded .son = s.arrears)
    (h : ∀ p, 0 < s.awarded p → s.familyMember p = true ∧ s.commonHousehold p = true) :
    ¬ Deontic.Clash toHousehold.deontic asProbateSays.deontic s :=
  fun hc => hc s.awarded ⟨⟨hsum, h⟩, fun _ => rfl⟩

/-- The reading not taken: the household only receives the money and settles with the heirs afterwards. First the payment by the body, second what each
person keeps in the end. The federal article says 'isplaćuju se', of the payment itself. -/
def householdReceives : Norm Situation (Payment × Payment) :=
  { source := toHousehold.source, scope := toHousehold.scope
    deontic := .duty fun s c => c.1 .widow + c.1 .son = s.arrears ∧ ∀ p, 0 < c.1 p → s.familyMember p = true ∧ s.commonHousehold p = true }

def heirsKeep : Norm Situation (Payment × Payment) :=
  { source := asProbateSays.source, scope := asProbateSays.scope
    deontic := .duty fun s c => ∀ p, c.2 p = s.awarded p }

theorem no_collision_if_household_settles : ¬ Collide householdReceives heirsKeep witness :=
  fun hc => hc.2.2 (fun p => if p = .widow then 60000 else 0, witness.awarded)
    ⟨⟨by decide, by intro p; cases p <;> decide⟩, fun _ => rfl⟩

end BihLaw.Findings.Bih4460CrossCheck
