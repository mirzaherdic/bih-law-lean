import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2653: fracture of the lower jaw with the mouth opening exactly 20 mm: 20–30 % ('30 i 20 mm') vs 40–50 % ('20 i 10 mm'), points 84 and 85

Lista invaliditeta, Službene novine Federacije BiH 63/21 (`corpus/fbih/lista-invaliditeta`), part of the rulebook on medical assessment of the same
issue. Formalized in MH-3074.

**The text.** Point 84: 'Prijelom donje vilice sa ograničenjem otvaranja usta 30 i 20 mm | 20-30%'; point 85: 'Prijelom donje vilice sa ograničenjem otvaranja usta
20 i 10 mm | 40-50%'; point 86: 'Maksimalno otvaranje usta ispod 10 mm | 50-80%'.

**The shared limit.** Both points print the number 20. '30 i 20 mm' is short for a range of openings, from 30 down to 20: point 86 goes on with 'ispod 10 mm', so the numbers
are what the mouth still opens, and the percentage grows as they fall. It also shows that the last number counts: 10 mm is not 'ispod 10', so it belongs to
'20 i 10', or it would be in no point (`ten_only_in_85`). Read alike, '30 i 20' includes 20. `apart_if_end_excluded` is the other reading. If the numbers were
single values and no range, 20 mm would still be named by both.

Modelling choices.
* **Situation.** The List covers damage that is lasting and cannot be removed by medical rehabilitation (čl. 2) and persons who do not already
  hold rights acquired before it came into force (čl. 1 st. 1, 3). Both conditions are in both norms (`underList`, `lasting`).
* **Conduct.** The percentage the physician fixes for this one damage (rulebook 63/21 čl. 18 st. 1, 2: 'izražava se u procentima prema Listi',
  'pojedinačni procenat za svako oštećenje'). The increase up to 20 of List čl. 6 is for the total of several damages and comes after it.
* **Priority.** One act of one day; the two classes cross and neither contains the other; neither the List nor the rulebook has a clause on a shared limit
  or on the more favourable percentage. Čl. 7 (analogy) is only for damage the List does not name.
* **Opening** in whole millimetres. Point 83 (badly healed, teeth that no longer meet) and point 87 (false joint) are other damages.
-/

namespace BihLaw.Findings.Bih2653

open BihLaw.Patterns

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Lista invaliditeta",
    gazette := "Službene novine Federacije BiH 63/21", article }

/-- A person with a fracture of the lower jaw. -/
structure Jaw where
  /-- no rights acquired before the List (čl. 1 st. 1, 3) -/
  underList : Bool
  /-- lasting damage that rehabilitation cannot remove (čl. 2) -/
  lasting : Bool
  /-- 'prijelom donje vilice' -/
  fracture : Bool
  /-- how far the mouth opens, in millimetres -/
  openingMm : Nat
  deriving Repr

/-- Point 84: "Prijelom donje vilice sa ograničenjem otvaranja usta 30 i 20 mm | 20-30%". Conditions: čl. 1 and 2; a fracture of the lower jaw; an
opening of 30 down to 20 mm, both ends included. -/
def point84 : Norm Jaw Nat :=
  { source := src "Prilog tač. 84"
    scope := fun s => s.underList = true ∧ s.lasting = true ∧ s.fracture = true ∧ 20 ≤ s.openingMm ∧ s.openingMm ≤ 30
    deontic := .duty fun _ p => 20 ≤ p ∧ p ≤ 30 }

/-- Point 85: "Prijelom donje vilice sa ograničenjem otvaranja usta 20 i 10 mm | 40-50%". Conditions as above; 20 down to 10 mm, both ends included. -/
def point85 : Norm Jaw Nat :=
  { source := src "Prilog tač. 85"
    scope := fun s => s.underList = true ∧ s.lasting = true ∧ s.fracture = true ∧ 10 ≤ s.openingMm ∧ s.openingMm ≤ 20
    deontic := .duty fun _ p => 40 ≤ p ∧ p ≤ 50 }

/-- Point 86: "Maksimalno otvaranje usta ispod 10 mm | 50-80%". Used only in the control. -/
def point86 : Norm Jaw Nat :=
  { source := src "Prilog tač. 86"
    scope := fun s => s.underList = true ∧ s.lasting = true ∧ s.openingMm < 10
    deontic := .duty fun _ p => 50 ≤ p ∧ p ≤ 80 }

def jaw (mm : Nat) : Jaw := { underList := true, lasting := true, fracture := true, openingMm := mm }

/-- Witness: the mouth opens exactly 20 mm after a fracture of the lower jaw. -/
def witness : Jaw := jaw 20

theorem collide : Collide point84 point85 witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl (by simp [point84, witness, jaw]),
    Norm.applies_of_no_exceptions rfl (by simp [point85, witness, jaw]), ?_⟩
  rintro p ⟨h1, h2⟩
  have a : 20 ≤ p ∧ p ≤ 30 := h1
  have b : 40 ≤ p ∧ p ≤ 50 := h2
  omega

/-- The witness in words: a first applicant whose mouth opens 20 mm after a fracture of the lower jaw. Point 84 allows at most 30 %, point 85 at least
40 %. At 25 mm only point 84 governs, at 15 mm only point 85. -/
theorem conflict : GenuineConflict point84 point85 :=
  genuine_of_one_act collide rfl (t₁ := jaw 25) (t₂ := jaw 15)
    (by simp [point84, jaw]) (by simp [point85, jaw]) (by simp [point85, jaw]) (by simp [point84, jaw])
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: the points meet at 20 mm and nowhere else. -/
theorem only_at_twenty (s : Jaw) (ha : point84.scope s) (hb : point85.scope s) : s.openingMm = 20 := by
  simp only [point84, point85] at ha hb
  omega

/-- The sign for the end: 10 mm is not 'ispod 10 mm', so only '20 i 10 mm' with its last number can hold it. -/
theorem ten_only_in_85 : point85.scope (jaw 10) ∧ ¬ point86.scope (jaw 10) := by
  simp [point85, point86, jaw]

/-- Point 84 read as 'from 30 to over 20 mm'. -/
def point84Above : Norm Jaw Nat := { point84 with scope := fun s => point84.scope s ∧ 20 < s.openingMm }

/-- Control: on that reading nothing collides. -/
theorem apart_if_end_excluded : ¬ GenuineConflict point84Above point85 :=
  not_genuine_of_no_collide fun s ⟨ha, hb, _⟩ => by
    have h1 : 20 < s.openingMm := ha.1.2
    have h2 : s.openingMm ≤ 20 := hb.1.2.2.2.2
    omega

end BihLaw.Findings.Bih2653
