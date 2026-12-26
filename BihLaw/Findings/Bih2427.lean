import BihLaw.Findings.Bih2426

/-!
# BIH-2427: death of a Posavski police officer's spouse or child: two average net salaries (Uredba čl. 11 st. 3 tač. b) vs three (KU čl. 46 st. 2)

Formalized in MH-1834. Acts, short names and the question 'decree or agreement': `BihLaw/Findings/Bih2426.lean`.

Decree:
* čl. 11 st. 3: 'Pravo na jednokratnu naknadu utvrđuje se: … b) u slučaju smrti bračnog druga, djeteta ili unučeta bez oba roditelja pod uvjetima iz članka
  14. (2) ove Uredbe, u iznosu od dvije prosječne mjesečne neto plaće isplaćene u Federaciji Bosne i Hercegovine …'
* čl. 11 st. 4: 'Naknade za slučaj smrti iz stavka (3) a) i b) ovog članka isplaćuju se policijskom službeniku, ukoliko su članovi uže obitelji živjeli u
  zajedničkom domaćinstvu sa policijskim službenikom.' Čl. 14 tač. a, b, e: the spouse, child (by age, schooling or incapacity for work) and grandchild
  are members of the immediate family if they live in the household.

KU čl. 46 st. 2: 'U slučaju smrti supružnika, djeteta i roditelja u skrbi uposlenika, uposlenik ima pravo na novčanu pomoć u visini tri iznosa prosječne
plaće isplaćene u Federaciji po posljednjem objavljenom statističkom podatku.'

Law čl. 101 st. 1 tač. d gives the allowance 'u slučaju smrti člana uže obitelji'; čl. 102 leaves criteria, conditions and amounts to the Government's bylaw.

Modelling choices.
* Situation: one death in the officer's family. The conditions of čl. 14 on a child (age, schooling, incapacity) are one field with the household,
  `decreeFamily`: the deceased was a member of the immediate family in the decree's sense.
* That condition decides whether the decree's sum is paid (st. 4), so it stands in the amount: two averages, or none. The scopes are the events the two
  provisions name. They cross: an orphan grandchild is in the decree's list only, a parent in the officer's care in this item of KU only. Compared on a
  spouse's death alone, the scopes are equal and the result is the same (`conflict_spouse`).
* Both averages are read as net: KU says 'prosječne plaće' here and 'prosječne neto plaće' in st. 3. A gross average would widen the difference.
* One sum is paid for one death: both compensate the same event from the same payer, and KU does not say that its sum is added to the decree's.
-/

namespace BihLaw.Findings.Bih2427

open BihLaw BihLaw.Patterns
open BihLaw.Findings.Bih2426 (agreementNorm decreeNorm equalRank unsettled_shared settled_shared)

inductive Relative where
  | spouse
  | child
  /-- 'unuče bez oba roditelja' -/
  | orphanGrandchild
  /-- 'roditelj u skrbi uposlenika' -/
  | parentInCare
  | other
  deriving Repr, DecidableEq

/-- A death in a police officer's family. -/
structure Death where
  deceased : Relative
  /-- The deceased lived in the officer's household and met the other conditions of decree čl. 14. -/
  decreeFamily : Bool
  /-- The average net salary in the Federation, as last published, in fening. -/
  federalAverage : Nat
  deriving Repr

/-- What the decree pays: two averages, if čl. 11 st. 4 and čl. 14 are met. -/
def decreeAmount (d : Death) : Qty .fening := ⟨if d.decreeFamily then 2 * d.federalAverage else 0⟩

def agreementAmount (d : Death) : Qty .fening := ⟨3 * d.federalAverage⟩

/-- Decree čl. 11 st. 3 tač. b with st. 4 (quoted above). Conditions: death of a spouse, a child or an orphan grandchild. -/
def decree : Norm Death (Qty .fening) :=
  decreeNorm "čl. 11 st. 3 tač. b" (fun d => d.deceased = .spouse ∨ d.deceased = .child ∨ d.deceased = .orphanGrandchild) (exactly decreeAmount)

/-- KU čl. 46 st. 2 (quoted above). Conditions: death of a spouse, a child or a parent in the officer's care. -/
def agreement : Norm Death (Qty .fening) :=
  agreementNorm "čl. 46 st. 2" (fun d => d.deceased = .spouse ∨ d.deceased = .child ∨ d.deceased = .parentInCare) (exactly agreementAmount)

/-- The spouse, living in the officer's household, dies; an average of 1.600 KM (illustrative). -/
def witness : Death := { deceased := .spouse, decreeFamily := true, federalAverage := 160000 }

theorem not_narrower : ¬ MoreSpecific decree agreement :=
  not_moreSpecific_of (t := ⟨.orphanGrandchild, true, 0⟩) (Or.inr (Or.inr rfl)) (fun h => by rcases h with h | h | h <;> cases h)

theorem unsettled : ¬ Settled agreement decree ∧ ¬ Settled decree agreement := unsettled_shared not_narrower

theorem amounts_differ (d : Death) (h : 0 < d.federalAverage) : agreementAmount d ≠ decreeAmount d := by
  apply Qty.ne_of_val_ne
  show 3 * d.federalAverage ≠ if d.decreeFamily then 2 * d.federalAverage else 0
  split <;> omega

/-- Every death of a spouse or child, in the household or not. -/
theorem collide_always (d : Death) (hd : d.deceased = .spouse ∨ d.deceased = .child) (h : 0 < d.federalAverage) : Collide agreement decree d :=
  ⟨Norm.applies_of_no_exceptions rfl (hd.elim Or.inl fun h => Or.inr (Or.inl h)),
    Norm.applies_of_no_exceptions rfl (hd.elim Or.inl fun h => Or.inr (Or.inl h)), clash_exactly (amounts_differ d h)⟩

/-- An officer's spouse, who lived in the household, dies: the agreement gives 4.800 KM, the decree 3.200 KM. One sum is paid. The agreement must accord
with the decree, while its clause and later date point to itself: no reconciling rule decides. -/
theorem conflict : GenuineConflict agreement decree :=
  ⟨witness, collide_always witness (Or.inl rfl) (by decide), unsettled⟩

/-- The same with both provisions taken on a spouse's death alone. -/
theorem conflict_spouse :
    GenuineConflict (agreementNorm "čl. 46 st. 2" (fun d : Death => d.deceased = .spouse) (exactly agreementAmount))
      (decreeNorm "čl. 11 st. 3 tač. b" (fun d : Death => d.deceased = .spouse) (exactly decreeAmount)) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, clash_exactly (amounts_differ _ (by decide))⟩,
    unsettled_shared fun h => h.2.elim fun _ ht => ht.2 ht.1⟩

/-- Control, the other reading of Zakon o radu čl. 141 st. 1: decree and agreement stand equal, and the agreement prevails. -/
theorem settled_if_equal : Settled agreement (equalRank decree) := settled_shared not_narrower

end BihLaw.Findings.Bih2427
