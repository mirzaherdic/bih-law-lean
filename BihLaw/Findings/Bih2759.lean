import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2759 (rejected): the minimum sum of a lawyer's liability insurance, set by the Bar Association and by the law (FBiH Zakon o advokaturi čl. 39 st. 4, čl. 40 st. 1, čl. 15 st. 1)

Decided in MH-1980. Text: the Parliament's copy of the law as adopted (1/25), not compared with the gazette page.

* Čl. 39 st. 4: 'Advokatska komora utvrđuje minimalnu sumu osiguranja za štetu od profesionalne odgovornosti.'
* Čl. 40 st. 1: 'Najniža suma osiguranja, po osiguranom slučaju, bez ograničenja broja slučajeva, iznosi: a) 250.000 KM za advokata, … b) 1.000.000 KM za advokatsko društvo.'
* Čl. 15 st. 1: the lawyer must insure 'na sumu ne manju od minimalne sume osiguranja … utvrđene ovim zakonom'.

Why nothing collides.
1. **The insured.** Every one of these sums is a lowest sum ('minimalna', 'najniža', 'ne manju od'). Two floors never clash: insurance for the higher one keeps both, whatever sum the Bar Association sets
   (`insured_not_genuine`). No article says that a lawyer may insure for no more than 250,000 KM.
2. **The Bar Association.** Čl. 39 st. 4 tells it to set a minimum sum, not that it may choose any. A decision with the law's own sum does what čl. 39 asks and keeps čl. 40, whether čl. 40 is a floor for the
   decision (`association_not_genuine`) or fixes the sum exactly (`association_not_genuine_if_exact`).

Both are inferences from the words, so the other reading is proved as a control: if čl. 39 st. 4 were a free choice of any sum, it would collide with čl. 40 where both speak of the same insured
(`conflict_if_free_choice`, `conflict_if_free_choice_and_exact`). Even then, if čl. 39 st. 4 also covers an insured for whom čl. 40 names no sum, čl. 40 is the narrower rule and prevails (`settled_if_wider`).
-/

namespace BihLaw.Findings.Bih2759

open BihLaw BihLaw.Patterns

/-- Whose insurance it is. Čl. 40 st. 1 names a sum for the first two only; čl. 39 st. 6 also asks the joint office for proof of insurance. -/
inductive Insured where
  | lawyer
  | partnership
  | jointOffice
  deriving Repr, DecidableEq

/-- Čl. 40 st. 1 names a sum: 'za advokata', 'za advokatsko društvo'. -/
def Named (k : Insured) : Prop := k = .lawyer ∨ k = .partnership

/-- The sums of čl. 40 st. 1, per insured event. Used only where `Named` holds. -/
def lawSum : Insured → Qty .fening
  | .lawyer => km 250000
  | .partnership => km 1000000
  | .jointOffice => km 0

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o advokaturi Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/25", article }

/-! ## The insured: for what sum to insure -/

/-- An insured and the minimum sum the Bar Association has set for it, if any. -/
structure Case where
  insured : Insured
  set : Option (Qty .fening)
  deriving Repr

/-- Čl. 39 st. 4 as it reaches the insured: where the Bar Association has set a minimum sum, the insurance is for no less. Conduct: the sum insured. -/
def associationFloor : Norm Case (Qty .fening) :=
  { source := src "čl. 39 st. 4"
    scope := fun c => c.set.isSome
    deontic := atLeast fun c => c.set.getD (km 0) }

/-- Čl. 40 st. 1 with čl. 15 st. 1: the insurance is for no less than the sum the law names. -/
def lawFloor : Norm Case (Qty .fening) :=
  { source := src "čl. 40 st. 1"
    scope := fun c => Named c.insured
    deontic := atLeast fun c => lawSum c.insured }

/-- The witness of the candidate: the Bar Association has set 400,000 KM for a lawyer. -/
def witness : Case := { insured := .lawyer, set := some (km 400000) }

/-- Both floors do govern the witness. -/
theorem both_apply : associationFloor.applies witness ∧ lawFloor.applies witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl (Or.inl rfl)⟩

/-- The finding fails for the insured: the higher of the two sums keeps both, whatever the Bar Association sets. -/
theorem insured_not_genuine : ¬ GenuineConflict associationFloor lawFloor :=
  not_genuine_of_no_clash fun s => not_clash_atLeast_atLeast _ _ s

/-! ## The Bar Association: what sum to set -/

/-- Čl. 39 st. 4 as the Association's task: 'utvrđuje minimalnu sumu'. Conduct: the sum it sets, if it sets one. -/
def mustSet : Norm Insured (Option (Qty .fening)) :=
  { source := src "čl. 39 st. 4"
    scope := fun _ => True
    deontic := .duty fun _ c => c.isSome }

/-- Čl. 40 st. 1 as a floor for the Association's decision: no sum below the law's. -/
def notBelowLaw : Norm Insured (Option (Qty .fening)) :=
  { source := src "čl. 40 st. 1"
    scope := Named
    deontic := .duty fun k c => ∀ q, c = some q → lawSum k ≤ q }

/-- Čl. 40 st. 1 read more strictly, with 'utvrđene ovim zakonom' (čl. 15 st. 1): the minimum is the law's sum and no other. -/
def exactlyLaw : Norm Insured (Option (Qty .fening)) :=
  { source := src "čl. 40 st. 1"
    scope := Named
    deontic := .duty fun k c => ∀ q, c = some q → q = lawSum k }

/-- The finding fails for the Bar Association: setting the law's own sum does its task and stays within čl. 40. -/
theorem association_not_genuine : ¬ GenuineConflict mustSet notBelowLaw :=
  not_genuine_of_no_clash fun s h =>
    h (some (lawSum s)) ⟨rfl, fun _ e => Nat.le_of_eq (congrArg Qty.val (Option.some.inj e))⟩

/-- The same where čl. 40 fixes the sum exactly. -/
theorem association_not_genuine_if_exact : ¬ GenuineConflict mustSet exactlyLaw :=
  not_genuine_of_no_clash fun s h => h (some (lawSum s)) ⟨rfl, fun _ e => (Option.some.inj e).symm⟩

/-! ## Controls: čl. 39 st. 4 as a free choice of any sum -/

/-- The reading not taken: the Association may set whatever sum it chooses, for the insured of čl. 40. -/
def freeChoice : Norm Insured (Option (Qty .fening)) :=
  { source := src "čl. 39 st. 4"
    scope := Named
    deontic := .permission fun _ c => c.isSome }

/-- Control: then it may set 100,000 KM for a lawyer, below the law's sum. -/
theorem conflict_if_free_choice : GenuineConflict freeChoice notBelowLaw :=
  ⟨.lawyer,
    ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), Norm.applies_of_no_exceptions rfl (Or.inl rfl),
      some (km 100000), rfl, fun h => absurd (h _ rfl) (by decide : ¬ km 250000 ≤ km 100000)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: the candidate's 400,000 KM collides only if the choice is free and čl. 40 also leaves no room above its sum. -/
theorem conflict_if_free_choice_and_exact : GenuineConflict freeChoice exactlyLaw :=
  ⟨.lawyer,
    ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), Norm.applies_of_no_exceptions rfl (Or.inl rfl),
      some (km 400000), rfl, fun h => absurd (h _ rfl) (by decide : ¬ km 400000 = km 250000)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The free choice for every insured, also one for whom čl. 40 names no sum. -/
def freeChoiceForAll : Norm Insured (Option (Qty .fening)) :=
  { freeChoice with scope := fun _ => True }

/-- Control: then čl. 40 is the narrower rule of the same act and prevails, as a floor and as an exact sum. -/
theorem settled_if_wider : Settled notBelowLaw freeChoiceForAll ∧ Settled exactlyLaw freeChoiceForAll :=
  have narrower : (∀ t, Named t → True) ∧ ∃ t, True ∧ ¬ Named t :=
    ⟨fun _ _ => trivial, .jointOffice, trivial, by unfold Named; decide⟩
  ⟨settled_specialis_within_act rfl rfl rfl narrower (fun _ h => h) (fun _ h => h) (fun _ h => h),
    settled_specialis_within_act rfl rfl rfl narrower (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2759
