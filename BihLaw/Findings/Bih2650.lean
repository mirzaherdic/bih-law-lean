import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2650: badly healed fracture of the lower leg, shortened by exactly 7 cm: 40 % ('4 - 7 cm') vs 50–60 % ('7 - 12 cm'), point 39 b)

Lista invaliditeta, Službene novine Federacije BiH 63/21 (`corpus/fbih/lista-invaliditeta`), part of the rulebook on medical assessment of the same
issue. Formalized in MH-3074.

**The text.** Point 39 b): 'Loše srastao prijelom potkoljenice sa deformacijom i devijacijom stopala, ožiljcima i otokom: … - sa skraćenjem od 4 - 7 cm | 40%
- sa skraćenjem od 7 - 12 cm ( ako je potkoljenica afunkcionalna cijeni se u visini 60% ) | 50-60%'; below it: 'Ako su promjene prijeloma podkoljenice
obostrane procenat se uvećava od 10-30% ovisno o težini promjena'.

**The shared limit.** Both indents print the number 7 as an end, in the same form 'od … - …'. The words do not say that one of them leaves it out. The List counts both
ends where it writes two numbers with a dash, since otherwise its classes would leave holes (MMSE '18-20', '21-22', points 204, 205; stiff knee '60-90
stepeni' and then 'više od 90', note after point 46; curvature '25- 45 stepeni' and then 'više od 45', point 143). If both indents left out 7, such a leg
would be in neither. `apart_if_end_excluded` is the reading that gives 7 cm to the higher class alone.

Modelling choices.
* **Situation.** The List covers damage that is lasting and cannot be removed by medical rehabilitation (čl. 2) and persons who do not already
  hold rights acquired before it came into force (čl. 1 st. 1, 3). Both conditions are in both norms (`underList`, `lasting`).
* **Conduct.** The percentage the physician fixes for this one damage (rulebook 63/21 čl. 18 st. 1, 2: 'izražava se u procentima prema Listi',
  'pojedinačni procenat za svako oštećenje'). The increase up to 20 of List čl. 6 is for the total of several damages and comes after it.
* **Priority.** One act of one day; the two classes cross and neither contains the other; neither the List nor the rulebook has a clause on a shared limit
  or on the more favourable percentage. Čl. 7 (analogy) is only for damage the List does not name.
* **Changes on both sides** raise the percentage by 10 to 30 points, in both indents; then the ranges (50 to 70, 60 to 90) meet
  (`no_clash_on_both_sides`). The witness has one broken leg.
* **A lower leg without function**: the second indent fixes 60 % itself; for the first, čl. 8 (assessed as an amputation) is an exception. The
  witness keeps its function.
-/

namespace BihLaw.Findings.Bih2650

open BihLaw.Patterns

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Lista invaliditeta",
    gazette := "Službene novine Federacije BiH 63/21", article }

/-- A badly healed fracture of the lower leg. -/
structure Leg where
  /-- no rights acquired before the List (čl. 1 st. 1, 3) -/
  underList : Bool
  /-- lasting damage that rehabilitation cannot remove (čl. 2) -/
  lasting : Bool
  /-- 'loše srastao … sa deformacijom i devijacijom stopala, ožiljcima i otokom' -/
  badlyHealed : Bool
  /-- shortening, in millimetres -/
  shorterMm : Nat
  /-- 'promjene … obostrane' -/
  bothSides : Bool
  /-- 'afunkcionalna' (the second indent), 'funkcionalno neupotrebljiv' (čl. 8) -/
  useless : Bool
  deriving Repr

/-- Čl. 8: "Ako je do oštećenja dijela tijela ili organa došlo u tolikoj mjeri da je funkcionalno neupotrebljiv, cijeni se kao amputacija". -/
def asAmputation : Exception Leg := { source := src "čl. 8", holds := fun s => s.useless = true }

/-- Point 39 b), second indent: "- sa skraćenjem od 4 - 7 cm | 40%", with the lead-in of b) and the increase for both sides.
Conditions: čl. 1 and 2; badly healed as b) describes; 4 to 7 cm, both ends included. -/
def fourToSeven : Norm Leg Nat :=
  { source := src "Prilog tač. 39 b, alineja 2"
    scope := fun s => s.underList = true ∧ s.lasting = true ∧ s.badlyHealed = true ∧ 40 ≤ s.shorterMm ∧ s.shorterMm ≤ 70
    exceptions := [asAmputation]
    deontic := .duty fun s p => (s.bothSides = false → p = 40) ∧ (s.bothSides = true → 50 ≤ p ∧ p ≤ 70) }

/-- Point 39 b), third indent: "- sa skraćenjem od 7 - 12 cm ( ako je potkoljenica afunkcionalna cijeni se u visini 60% ) | 50-60%".
Conditions: čl. 1 and 2; badly healed as b) describes; 7 to 12 cm, both ends included. -/
def sevenToTwelve : Norm Leg Nat :=
  { source := src "Prilog tač. 39 b, alineja 3"
    scope := fun s => s.underList = true ∧ s.lasting = true ∧ s.badlyHealed = true ∧ 70 ≤ s.shorterMm ∧ s.shorterMm ≤ 120
    deontic := .duty fun s p =>
      (s.bothSides = false → 50 ≤ p ∧ p ≤ 60 ∧ (s.useless = true → p = 60)) ∧
      (s.bothSides = true → 60 ≤ p ∧ p ≤ 90 ∧ (s.useless = true → 70 ≤ p)) }

def leg (mm : Nat) : Leg :=
  { underList := true, lasting := true, badlyHealed := true, shorterMm := mm, bothSides := false, useless := false }

/-- Witness: one lower leg, badly healed, exactly 7 cm shorter. -/
def witness : Leg := leg 70

theorem collide : Collide fourToSeven sevenToTwelve witness := by
  refine ⟨⟨by simp [fourToSeven, witness, leg], by simp [fourToSeven, asAmputation, witness, leg]⟩,
    Norm.applies_of_no_exceptions rfl (by simp [sevenToTwelve, witness, leg]), ?_⟩
  rintro p ⟨⟨h1, _⟩, ⟨h2, _⟩⟩
  have a := h1 rfl
  have b := (h2 rfl).1
  omega

/-- The witness in words: a first applicant with one badly healed lower leg, 7 cm shorter but still of use. The second indent fixes 40 %, the third at least
50 %. A leg 5 cm shorter is in the second alone, one 9 cm shorter in the third alone. -/
theorem conflict : GenuineConflict fourToSeven sevenToTwelve :=
  genuine_of_one_act collide rfl (t₁ := leg 50) (t₂ := leg 90)
    (by simp [fourToSeven, leg]) (by simp [sevenToTwelve, leg]) (by simp [sevenToTwelve, leg]) (by simp [fourToSeven, leg])
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: the indents meet at 7 cm and nowhere else. -/
theorem only_at_seven (s : Leg) (ha : fourToSeven.scope s) (hb : sevenToTwelve.scope s) : s.shorterMm = 70 := by
  simp only [fourToSeven, sevenToTwelve] at ha hb
  omega

/-- Control: with changes on both sides 70 % honours both indents. -/
theorem no_clash_on_both_sides (s : Leg) (h : s.bothSides = true) :
    ¬ Deontic.Clash fourToSeven.deontic sevenToTwelve.deontic s := by
  intro hc
  exact hc 70 ⟨by simp [h], by simp [h]⟩

/-- The second indent read as 'from 4 to under 7 cm'. -/
def fourToBelowSeven : Norm Leg Nat := { fourToSeven with scope := fun s => fourToSeven.scope s ∧ s.shorterMm < 70 }

/-- Control: on that reading nothing collides. -/
theorem apart_if_end_excluded : ¬ GenuineConflict fourToBelowSeven sevenToTwelve :=
  not_genuine_of_no_collide fun s ⟨ha, hb, _⟩ => by
    have h1 : s.shorterMm < 70 := ha.1.2
    have h2 : 70 ≤ s.shorterMm := hb.1.2.2.2.1
    omega

end BihLaw.Findings.Bih2650
