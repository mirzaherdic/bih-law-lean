import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2652: total loss of hearing of exactly 70 % by Fowler: 40 % ('70-90%') vs 30 % ('60-70%'), point 115 e) and f)

Lista invaliditeta, Službene novine Federacije BiH 63/21 (`corpus/fbih/lista-invaliditeta`), part of the rulebook on medical assessment of the same
issue. Formalized in MH-3074.

**The text.** Point 115, 'SLUH': 'e) Ukupan gubitak sluha po Fowleru 70-90% | 40%'; 'f) Ukupan gubitak sluha po Fowleru 60-70% | 30%'.

**The shared limit.** Both items print the number 70 as an end, in the same words and form. Point 115 itself counts the end after a dash: '95-100%' (items a, c) must include
100, or a person who hears nothing would be in no item; so do other classes of the List (MMSE '18-20', '21-22', points 204, 205; stiff knee '60-90
stepeni' and then 'više od 90'). If both items left out 70, such a person would be in neither. `apart_if_end_excluded` is the reading that gives 70 % to item e) alone.

Modelling choices.
* **Situation.** The List covers damage that is lasting and cannot be removed by medical rehabilitation (čl. 2) and persons who do not already
  hold rights acquired before it came into force (čl. 1 st. 1, 3). Both conditions are in both norms (`underList`, `lasting`).
* **Conduct.** The percentage the physician fixes for this one damage (rulebook 63/21 čl. 18 st. 1, 2: 'izražava se u procentima prema Listi',
  'pojedinačni procenat za svako oštećenje'). The increase up to 20 of List čl. 6 is for the total of several damages and comes after it.
* **Priority.** One act of one day; the two classes cross and neither contains the other; neither the List nor the rulebook has a clause on a shared limit
  or on the more favourable percentage. Čl. 7 (analogy) is only for damage the List does not name.
* **The loss** is the total one ('ukupan gubitak'), in tenths of a percent.
* **Loss of hearing from old age** is left out of account (čl. 11 st. 1, 2: 'staračkog gubitka sluha (presbiacusis - presbyacusis)'): an exception
  of both items.
-/

namespace BihLaw.Findings.Bih2652

open BihLaw.Patterns

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Lista invaliditeta",
    gazette := "Službene novine Federacije BiH 63/21", article }

/-- A person's loss of hearing. -/
structure Hearing where
  /-- no rights acquired before the List (čl. 1 st. 1, 3) -/
  underList : Bool
  /-- lasting damage that rehabilitation cannot remove (čl. 2) -/
  lasting : Bool
  /-- 'ukupan gubitak sluha po Fowleru', in tenths of a percent -/
  lossTenths : Nat
  /-- the loss of old age (čl. 11 st. 2) -/
  fromAge : Bool
  deriving Repr

/-- Čl. 11 st. 1, 2: "Fiziološke promjene u starosti po ovoj Listi ne uzimaju se u obzir prilikom ocjene"; among them "staračkog gubitka sluha". -/
def oldAge : Exception Hearing := { source := src "čl. 11 st. 1, 2", holds := fun s => s.fromAge = true }

/-- Point 115 e): "Ukupan gubitak sluha po Fowleru 70-90% | 40%". Conditions: čl. 1 and 2; 70 to 90 %, both ends included. -/
def itemE : Norm Hearing Nat :=
  { source := src "Prilog tač. 115 e"
    scope := fun s => s.underList = true ∧ s.lasting = true ∧ 700 ≤ s.lossTenths ∧ s.lossTenths ≤ 900
    exceptions := [oldAge]
    deontic := .duty fun _ p => p = 40 }

/-- Point 115 f): "Ukupan gubitak sluha po Fowleru 60-70% | 30%". Conditions: čl. 1 and 2; 60 to 70 %, both ends included. -/
def itemF : Norm Hearing Nat :=
  { source := src "Prilog tač. 115 f"
    scope := fun s => s.underList = true ∧ s.lasting = true ∧ 600 ≤ s.lossTenths ∧ s.lossTenths ≤ 700
    exceptions := [oldAge]
    deontic := .duty fun _ p => p = 30 }

def hearing (tenths : Nat) : Hearing :=
  { underList := true, lasting := true, lossTenths := tenths, fromAge := false }

/-- Witness: a total loss of hearing of exactly 70 %. -/
def witness : Hearing := hearing 700

theorem collide : Collide itemE itemF witness := by
  refine ⟨⟨by simp [itemE, witness, hearing], by simp [itemE, oldAge, witness, hearing]⟩,
    ⟨by simp [itemF, witness, hearing], by simp [itemF, oldAge, witness, hearing]⟩, ?_⟩
  rintro p ⟨h1, h2⟩
  have a : p = 40 := h1
  have b : p = 30 := h2
  omega

/-- The witness in words: a first applicant who lost 70 % of hearing by Fowler, not from old age. Item e) fixes 40 %, item f) 30 %. At 80 % only e)
governs, at 65 % only f). -/
theorem conflict : GenuineConflict itemE itemF :=
  genuine_of_one_act collide rfl (t₁ := hearing 800) (t₂ := hearing 650)
    (by simp [itemE, hearing]) (by simp [itemF, hearing]) (by simp [itemF, hearing]) (by simp [itemE, hearing])
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: the items meet at 70 % and nowhere else. -/
theorem only_at_seventy (s : Hearing) (he : itemE.scope s) (hf : itemF.scope s) : s.lossTenths = 700 := by
  simp only [itemE, itemF] at he hf
  omega

/-- Item f) read as 'from 60 to under 70 %'. -/
def itemFBelow : Norm Hearing Nat := { itemF with scope := fun s => itemF.scope s ∧ s.lossTenths < 700 }

/-- Control: on that reading nothing collides. -/
theorem apart_if_end_excluded : ¬ GenuineConflict itemE itemFBelow :=
  not_genuine_of_no_collide fun s ⟨ha, hb, _⟩ => by
    have h1 : 700 ≤ s.lossTenths := ha.1.2.2.1
    have h2 : s.lossTenths < 700 := hb.1.2
    omega

end BihLaw.Findings.Bih2652
