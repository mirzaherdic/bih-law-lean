import BihLaw.Patterns.Numeric

/-!
# BIH-4407: a demobilised veteran in Kanton Sarajevo dies while the claim to the subsistence allowance is pending: the close family go on using the right (čl. 73 st. 2) vs the right cannot pass to another person (čl. 60 st. 6)

Formalized in MH-3755. Kanton Sarajevo, Zakon o dopunskim pravima boraca – branitelja Bosne i Hercegovine (31/22 with 8/24 and 13/25, consolidated by the project). Both rules are of 31/22; 8/24 only changed the number of čl. 60 st. 6.

* Čl. 73 st. 1: rights of this law 'mogu se koristiti dok postoje propisani uvjeti … i ne mogu se nasljeđivati, niti prenositi na druga lica.'
* Čl. 73 st. 2: 'U slučaju smrti borca - branitelja BiH i ratnog vojnog invalida, po ovom zakonu, nastavljaju koristiti dopunska prava za koja je umrli započeo proceduru ostvarivanja za života njegovi članovi uže porodice (bračni drug, djeca do
  navršenih 18 godina života, odnosno 25. godina života ako se nalaze na redovnom školovanju), odnosno do realizacije ostarivanja započetog prava.'
* Čl. 60 st. 6: 'Pravo na novčanu egzistencijalnu naknadu ne može se prenijeti na drugo lice.'
* Čl. 60 st. 2 tač. a: the right ends 'smrću korisnika'. Who died before the decision was no user yet, so this item does not meet čl. 73 st. 2 (`death_item_not_met`).
* The allowance is a 'dopunsko pravo' (čl. 6 st. 1 tač. cc).

**Priority.** One act, no clause between the two. The conditions cross: čl. 73 st. 2 is on every supplementary right, čl. 60 st. 6 on every transfer of this one.

**What the words leave open**, each proved below; none of them is decided by the text:
* The ban may only repeat čl. 73 st. 1 for this right; then the exception in čl. 73 st. 2 covers it too (`no_conflict_if_ban_repeats_general_rule`). Against it: a repetition would add nothing, and čl. 60 takes the ban from the federal law (54/19 čl. 26
  st. 2), which has no rule on a pending claim.
* The family may get only what was due to the deceased, 'do realizacije … započetog prava', and no allowance of their own months (`no_collision_if_arrears_only`). Against it: 'nastavljaju koristiti', and ages for the children.
* What is compared decides *specialis*, in either direction: čl. 73 st. 2 for this allowance alone prevails (`settled_for_family_if_compared_for_allowance`), čl. 60 st. 6 for pending claims alone prevails (`settled_for_ban_if_compared_for_pending_claims`).

The witness is a child: the widow has a right of her own (čl. 57 st. 3).
-/

namespace BihLaw.Findings.Bih4407

open BihLaw BihLaw.Patterns

def law (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o dopunskim pravima boraca – branitelja Bosne i Hercegovine"
    gazette := "Službene novine Kantona Sarajevo 31/22, 8/24, 13/25", article }

/-- Another person asks to take over a supplementary right of a veteran. -/
structure Takeover where
  /-- the right is the subsistence allowance (čl. 57); otherwise another right of čl. 6 -/
  allowance : Bool
  /-- the veteran has died -/
  death : Bool
  /-- the veteran had begun the procedure and it was not yet decided at the death -/
  pending : Bool
  /-- the person is of the close family of čl. 73 st. 2, a child within the ages it gives -/
  closeFamily : Bool
  deriving DecidableEq, Repr

/-- What the service grants the other person. -/
inductive Grant where
  | nothing
  /-- what was due to the veteran up to the death -/
  | arrears
  /-- the allowance for the months after the death -/
  | goesOn
  deriving DecidableEq, Repr

/-- Čl. 73 st. 2 (quoted above). Conditions: the veteran's death, a procedure begun in life, a member of the close family. It allows the use to go on. -/
def familyGoesOn : Norm Takeover Grant :=
  { source := law "čl. 73 st. 2"
    scope := fun s => s.death = true ∧ s.pending = true ∧ s.closeFamily = true
    deontic := .permission fun _ c => c = .goesOn }

/-- Čl. 60 st. 6 (quoted above). Condition: the right is the subsistence allowance. Compliant: no other person is given the allowance to use. Sums due to the veteran are no transfer of the right. -/
def noTransfer : Norm Takeover Grant :=
  { source := law "čl. 60 st. 6", scope := fun s => s.allowance = true, deontic := .duty fun _ c => c ≠ .goesOn }

/-- A child of 16 whose father claimed the allowance and died before the decision. -/
def witness : Takeover := { allowance := true, death := true, pending := true, closeFamily := true }

/-- The same child, the father's claim having been for another right. -/
def otherRight : Takeover := { witness with allowance := false }

/-- A living user who wants to hand the allowance to someone else. -/
def living : Takeover := { allowance := true, death := false, pending := false, closeFamily := false }

/-- The witness in words: čl. 73 st. 2 lets the child go on using the right whose procedure the father began; čl. 60 st. 6 forbids giving this right to another person. One act, crossing conditions, no clause: no rule decides. -/
theorem conflict : GenuineConflict familyGoesOn noTransfer :=
  genuine_of_one_act (s := witness)
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ⟨.goesOn, rfl, fun h => h rfl⟩⟩ rfl
    (t₁ := otherRight) (t₂ := living)
    ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h) rfl (fun h => Bool.noConfusion h.1)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Controls -/

/-- Čl. 60 st. 2 tač. a: the death of a user, whose right was decided, ends the allowance. -/
def deathEnds : Norm Takeover Grant :=
  { source := law "čl. 60 st. 2 tač. a", scope := fun s => s.allowance = true ∧ s.death = true ∧ s.pending = false, deontic := .duty fun _ c => c ≠ .goesOn }

theorem death_item_not_met (s : Takeover) : ¬ Collide familyGoesOn deathEnds s :=
  fun ⟨⟨h1, _⟩, ⟨h2, _⟩, _⟩ => Bool.noConfusion (h1.2.1.symm.trans h2.2.2)

/-- The ban as a repetition of čl. 73 st. 1 for this right, with the exception of čl. 73 st. 2. -/
def noTransferAsRepetition : Norm Takeover Grant :=
  { noTransfer with exceptions := [{ source := law "čl. 73 st. 2", holds := familyGoesOn.scope }] }

theorem no_conflict_if_ban_repeats_general_rule : ¬ GenuineConflict familyGoesOn noTransferAsRepetition :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.mpr rfl, h.1.1.1⟩) h

/-- If the family may only collect what was due to the deceased, both are kept. -/
theorem no_collision_if_arrears_only (s : Takeover) :
    ¬ Collide { familyGoesOn with deontic := .permission fun _ c => c = .arrears } noTransfer s :=
  fun ⟨_, _, _, h1, h2⟩ => h2 (by intro h; rw [h1] at h; exact Grant.noConfusion h)

/-- Čl. 73 st. 2 compared for the allowance alone is the narrower rule: the family go on. -/
theorem settled_for_family_if_compared_for_allowance :
    Settled { familyGoesOn with scope := fun s => familyGoesOn.scope s ∧ s.allowance = true } noTransfer :=
  settled_specialis_within_act rfl rfl rfl ⟨fun _ h => h.2, living, rfl, fun h => Bool.noConfusion h.1.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 60 st. 6 compared for pending claims alone is the narrower rule: nothing passes. -/
theorem settled_for_ban_if_compared_for_pending_claims :
    Settled { noTransfer with scope := fun s => s.allowance = true ∧ familyGoesOn.scope s } familyGoesOn :=
  settled_specialis_within_act rfl rfl rfl ⟨fun _ h => h.2, otherRight, ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih4407
