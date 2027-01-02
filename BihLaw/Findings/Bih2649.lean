import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2649: thigh bone fracture, the leg shortened by exactly 7 cm: 30–40 % ('4-7 cm') vs 50–60 % ('7 cm i više'), point 47 b) and c)

Lista invaliditeta, Službene novine Federacije BiH 63/21 (`corpus/fbih/lista-invaliditeta`), part of the rulebook on medical assessment of the same
issue. Formalized in MH-3074.

**The text.** Point 47, 'STANJA NAKON PRIJELOMA BEDRENE KOSTI': 'b) Sa skraćenjem noge 4-7 cm (ako postoji kontraktura susjednih zglobova i deformitet
kosti procenat se uvećava za 10-20%) | 30-40%'; 'c) Skraćenje noge 7 cm i više (ako postoji uz skraćenje noge deformitet kosti ili kontraktura
susjednih zglobova procenat se uvećava za 10-30%) | 50-60%'.

**The shared limit.** Item c) names 7 cm in so many words. That '4-7' includes 7 is a reading, with signs in the List itself: where it writes two numbers with a
dash it counts both, since otherwise its classes would leave holes (MMSE '18-20', '21-22', '23-25', points 203 to 205; stiff knee '60-90 stepeni' and then
'više od 90', note after point 46; curvature '25- 45 stepeni' and then 'više od 45', point 143). `apart_if_end_excluded` is the other reading.

Modelling choices.
* **Situation.** The List covers damage that is lasting and cannot be removed by medical rehabilitation (čl. 2) and persons who do not already
  hold rights acquired before it came into force (čl. 1 st. 1, 3). Both conditions are in both norms (`underList`, `lasting`).
* **Conduct.** The percentage the physician fixes for this one damage (rulebook 63/21 čl. 18 st. 1, 2: 'izražava se u procentima prema Listi',
  'pojedinačni procenat za svako oštećenje'). The increase up to 20 of List čl. 6 is for the total of several damages and comes after it.
* **Priority.** One act of one day; the two classes cross and neither contains the other; neither the List nor the rulebook has a clause on a shared limit
  or on the more favourable percentage. Čl. 7 (analogy) is only for damage the List does not name.
* **The increases** in brackets are in the conduct, in points ('povećava za 10% | 70%' after 60 %, point 41 b). Item b) asks for contracture and
  deformity, item c) for one of them. With both, 60 % honours both items (`no_clash_with_both`); the witness has neither.
* **A useless leg** is assessed as an amputation (čl. 8): an exception of both items.
-/

namespace BihLaw.Findings.Bih2649

open BihLaw.Patterns

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Lista invaliditeta",
    gazette := "Službene novine Federacije BiH 63/21", article }

/-- The state after a fracture of the thigh bone. -/
structure Leg where
  /-- no rights acquired before the List (čl. 1 st. 1, 3) -/
  underList : Bool
  /-- lasting damage that rehabilitation cannot remove (čl. 2) -/
  lasting : Bool
  /-- shortening of the leg, in millimetres -/
  shorterMm : Nat
  /-- 'kontraktura susjednih zglobova' -/
  contracture : Bool
  /-- 'deformitet kosti' -/
  deformity : Bool
  /-- 'funkcionalno neupotrebljiv' (čl. 8) -/
  useless : Bool
  deriving Repr

/-- Čl. 8: "Ako je do oštećenja dijela tijela ili organa došlo u tolikoj mjeri da je funkcionalno neupotrebljiv, cijeni se kao amputacija". -/
def asAmputation : Exception Leg := { source := src "čl. 8", holds := fun s => s.useless = true }

/-- Point 47 b): "Sa skraćenjem noge 4-7 cm (ako postoji kontraktura susjednih zglobova i deformitet kosti procenat se uvećava za 10-20%) | 30-40%".
Conditions: čl. 1 and 2; 4 to 7 cm, both ends included. -/
def itemB : Norm Leg Nat :=
  { source := src "Prilog tač. 47 b"
    scope := fun s => s.underList = true ∧ s.lasting = true ∧ 40 ≤ s.shorterMm ∧ s.shorterMm ≤ 70
    exceptions := [asAmputation]
    deontic := .duty fun s p =>
      (s.contracture = true ∧ s.deformity = true → 40 ≤ p ∧ p ≤ 60) ∧
      (¬ (s.contracture = true ∧ s.deformity = true) → 30 ≤ p ∧ p ≤ 40) }

/-- Point 47 c): "Skraćenje noge 7 cm i više (ako postoji uz skraćenje noge deformitet kosti ili kontraktura susjednih zglobova procenat se uvećava za
10-30%) | 50-60%". Conditions: čl. 1 and 2; 7 cm or more. -/
def itemC : Norm Leg Nat :=
  { source := src "Prilog tač. 47 c"
    scope := fun s => s.underList = true ∧ s.lasting = true ∧ 70 ≤ s.shorterMm
    exceptions := [asAmputation]
    deontic := .duty fun s p =>
      (s.deformity = true ∨ s.contracture = true → 60 ≤ p ∧ p ≤ 90) ∧
      (¬ (s.deformity = true ∨ s.contracture = true) → 50 ≤ p ∧ p ≤ 60) }

def leg (mm : Nat) : Leg :=
  { underList := true, lasting := true, shorterMm := mm, contracture := false, deformity := false, useless := false }

/-- Witness: the leg is exactly 7 cm shorter, without contracture or deformity. -/
def witness : Leg := leg 70

theorem collide : Collide itemB itemC witness := by
  refine ⟨⟨by simp [itemB, witness, leg], by simp [itemB, asAmputation, witness, leg]⟩,
    ⟨by simp [itemC, witness, leg], by simp [itemC, asAmputation, witness, leg]⟩, ?_⟩
  rintro p ⟨⟨_, h1⟩, ⟨_, h2⟩⟩
  have a := h1 (by simp [witness, leg])
  have b := h2 (by simp [witness, leg])
  omega

/-- The witness in words: a first applicant whose leg stays 7 cm shorter after a fracture of the thigh bone, with free joints and a straight bone. Item b)
('4-7 cm') allows at most 40 %, item c) ('7 cm i više') at least 50 %. A leg 5 cm shorter is in b) alone, one 9 cm shorter in c) alone. -/
theorem conflict : GenuineConflict itemB itemC :=
  genuine_of_one_act collide rfl (t₁ := leg 50) (t₂ := leg 90)
    (by simp [itemB, leg]) (by simp [itemC, leg]) (by simp [itemC, leg]) (by simp [itemB, leg])
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: the items meet at 7 cm and nowhere else. -/
theorem only_at_seven (s : Leg) (hb : itemB.scope s) (hc : itemC.scope s) : s.shorterMm = 70 := by
  simp only [itemB, itemC] at hb hc
  omega

/-- Control: with contracture and deformity the increased ranges (40 to 60, 60 to 90) share 60 %. -/
theorem no_clash_with_both (s : Leg) (h1 : s.contracture = true) (h2 : s.deformity = true) :
    ¬ Deontic.Clash itemB.deontic itemC.deontic s := by
  intro h
  exact h 60 ⟨by simp [h1, h2], by simp [h1, h2]⟩

/-- Item b) read as 'from 4 to under 7 cm'. -/
def itemBBelow : Norm Leg Nat := { itemB with scope := fun s => itemB.scope s ∧ s.shorterMm < 70 }

/-- Control: on that reading nothing collides. -/
theorem apart_if_end_excluded : ¬ GenuineConflict itemBBelow itemC :=
  not_genuine_of_no_collide fun s ⟨ha, hb, _⟩ => by
    have h1 : s.shorterMm < 70 := ha.1.2
    have h2 : 70 ≤ s.shorterMm := hb.1.2.2
    omega

end BihLaw.Findings.Bih2649
